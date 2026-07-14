src: síntesis (respuesta a revisor externo)
title: Medición formal de la libertad — posicionar libertad-de-meta contra Pattanaik–Xu/Carter/Sen
o/: Claude Code, 2026-07-13

# Medición formal de la libertad — el hueco que señaló el revisor

**El problema, tal cual lo dijo el revisor:** el paper reclama "definir, formalizar
y cuantificar" la libertad (título; abstract, líneas 9–10; intro, línea 89–90) sin
engancharse con 30 años de literatura de medición formal de la libertad en teoría de
la elección social. Cita textual del revisor: *"saying 'I literally defined,
formalized and quantified freedom' is almost certainly not true, and leading with it
will get you desk-rejected before anyone reads your argument."* Si la novedad es
real, vive **contra** esa literatura ("mejoro a Carter/Pattanaik–Xu en X"), no en
fingir que el campo está vacío.

Verificado (ver `bibliografia.md §22` para IDs): la lista de 93→99 referencias del
paper no tenía **ninguna** entrada de Sen, Carter, Pattanaik, Xu, van Hees ni Sugden
antes de esta sesión. §6.2 "Trabajo relacionado" (línea 1077 de
`manuscript/paper.md`) es el lugar natural — ya cubre dinámica/teoría de juegos/AC/
bisimulación, pero no tiene ninguna entrada para la tradición filosófico-económica.

## Qué dice cada uno de los cinco autores citados

- **Pattanaik & Xu (1990).** Axiomatizan un *ranking* de conjuntos de oportunidad: la
  regla de cardinalidad ("más alternativas = más libertad") es la única consistente
  con tres axiomas (indiferencia entre situaciones sin-elección, independencia,
  monotonía estricta). **Estático**: compara conjuntos, no dice nada sobre cómo
  cambia la libertad en el tiempo ni sobre un punto de operación.
- **Carter (1999).** *A Measure of Freedom*. Distingue el valor **no-específico** de
  la libertad (poder hacer cosas en general) del valor **específico** (poder hacer
  esto en particular). Primer tratamiento sistemático de juicios de **grado**
  ("¿cuánta más libertad tengo si...?"), pero sigue siendo un marco de conteo/medida
  sobre el espacio de acciones disponibles, no una dinámica.
- **Sen (1985, 1992).** El enfoque de capacidades: la libertad relevante no es el
  resultado elegido sino el conjunto de *funcionamientos* alcanzables (capability
  set). Normativamente rico, pero — según la propia crítica de Sugden — sin un
  procedimiento operacional claro para pesar/comparar capacidades entre personas.
- **Sugden (1993).** Reseña de *Inequality Reexamined*: el enfoque de capacidades no
  da un marco operacional coherente para comparación interpersonal de bienestar —
  elegir y ponderar capacidades reintroduce el juicio subjetivo que se quería evitar.
- **Van Hees (1998).** Formaliza la libertad **negativa** (ausencia de restricciones)
  con las mismas herramientas axiomáticas de ranking de conjuntos — mismo registro
  estático que Pattanaik–Xu, aplicado a un concepto distinto de libertad (negativa
  vs. de elección).

## Dónde está realmente la diferencia (el argumento que hay que escribir, no solo citar)

Las cinco fuentes anteriores comparten un rasgo: son **estáticas** — rankean o miden
un conjunto de oportunidades / capacidades en un instante, sin una ecuación de
movimiento. La libertad-de-meta de este paper (Definición 4, §3, línea 240) es
distinta en género, no solo en detalle:

$$\mathcal{L}(v) := r'(v) = 1-\gamma(v), \qquad \gamma(v):=u'(v)$$

— es la **derivada local de una curva de reacción** en un punto de operación $v$: no
cuenta ni rankea un conjunto de alternativas, mide cuánto progreso neto compra cada
unidad de esfuerzo *en ese punto*, dentro de un sistema dinámico acoplado
persona-entorno (Definición 3). Es una cantidad **dinámica y local**, del mismo
género que un multiplicador de Lyapunov o una tasa de crecimiento marginal, no del
género de "contar cardinalidad de un conjunto de opciones".

Lo mismo aplica, con más fuerza todavía, a libertad-de-continuación
(Proposición 4/Apéndice B, $\rho(J)$ vs. 1): es un **criterio espectral** sobre la
linealización de un sistema dinámico en un punto fijo — no tiene análogo en
absoluto en Pattanaik–Xu/Carter/Sen, que no modelan sistemas dinámicos.

**Formulación honesta de la novedad (borrador, no pulido):** "Este trabajo no mide
libertad de la misma manera que Pattanaik–Xu/Carter — no rankea conjuntos de
oportunidad ni cuenta capacidades disponibles. Mide la libertad como una propiedad
**local e instantánea de una dinámica de acoplamiento** entre dos agentes (o entre
un agente y su entorno): cuánto se puede desviar la trayectoria del sistema (γ), y si
esa desviación se disipa o se amplifica bajo perturbación (ρ(J)). Es, en ese sentido,
más cercano en género a una condición de estabilidad de control (Kalman) que a un
axioma de teoría de la elección social — pero mide exactamente lo que esa literatura
llama libertad: el margen para actuar de otro modo."

**Falta para que esto sea un párrafo publicable, no solo esta nota:**
1. Decidir si esta comparación va en §6.2 (como entrada nueva del "trabajo
   relacionado") o si merece su propio sub-apartado ("§3.x — relación con la
   literatura de elección social") justo después de Definición 4, dado que ahí es
   donde se hace el reclamo fuerte de "definir/cuantificar".
2. Suavizar el título y el abstract — no decir "define, formaliza y cuantifica la
   libertad" sin calificar contra qué otras nociones de libertad se está definiendo
   (negativa, de elección, capacidad) y cuál NO se está reclamando resolver.
3. Verificar si Sen 1985/1992 y Sugden 1993 tienen alguna conexión con la parte de
   $V\cdot N$ (Definición 2) más allá de libertad-de-meta — Sen habla de
   *funcionamientos* (functionings), que podría tener eco en $V$ (querer) y $N$
   (poder/necesitar) — no explorado todavía, posible hilo J.13 si se confirma.

**Estado: argumento de posicionamiento borrador, no incorporado a
`manuscript/paper.md`.** Ver `bibliografia.md §22` para las citas verificadas.
