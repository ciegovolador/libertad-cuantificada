src: referencia
title: Recursive Self-Improvement (RSI) — conexión con el marco de libertad
o/: Claude Code (sesión 2026-07-14)

# RSI y el marco de libertad

El paper no nombra RSI explícitamente, pero su estructura formal es un
**tratamiento directo del problema**: un agente que reescribe sus propias reglas
mientras co-evoluciona con un entorno que hace lo mismo. Esta nota traza las
correspondencias.

## 1. El juego lento como auto-mejora

Definición 7 define dos escalas:
- **Capa rápida** `x_{t+1} = F(x_t; θ)`: conducta bajo reglas fijas.
- **Capa lenta** `θ_{k+1} = θ_k − η_s·g(x_k, θ_k)`: el agente reescribe
  sus propias reglas `(W_q, W_k)` descendiendo su energía libre `ℱ = −ln Z`.

Esto es auto-mejora literal. La energía libre `ℱ_P` depende del estado del
otro jugador — la atención mutua acopla los gradientes, y ningún agente
mejora en el vacío.

Cada `θ_t` del juego lento induce una versión distinta del espacio vital
(§4.5): el juego lento "no camina por el espacio vital, camina por el
espacio de las formas que ese espacio vital puede tomar". En RSI: cada
iteración de mejora cambia el paisaje en que la siguiente iteración opera.

## 2. El Teorema 1: criterio de convergencia para auto-mejora

Dado `θ*` estacionario y `J = Dḡ(θ*)` (Jacobiano del juego, Lema 2):

| Condición | Resultado | Lectura RSI |
|---|---|---|
| `J` positivo-estable (`min Re λ > 0`) | Convergencia exponencial local (§4.5.4) | La auto-mejora se estabiliza en un atractor |
| `∃λ` con `Re λ < 0` | Inestable | La auto-mejora diverge / escapa |
| `min Re λ = 0` | Inconcluso (frontera Hopf) | Transición RSI crítica — decide el orden superior |

## 3. Dos modos de fallo RSI = Dos Reinas Rojas

**RR1 — Persecución (`γ > 1`, Definición 4):** La pendiente de reacción del
entorno al esfuerzo supera 1. El agente empuja y el entorno responde más
fuerte. En RSI: la complejidad del entorno (o del propio proceso de mejora)
crece más rápido que la capacidad de mejora. La libertad-de-meta
`ℒ = 1 − γ` se vuelve negativa.

**RR2 — Reina Roja de reglas (Definición 9):** El juego lento no converge
porque la parte antisimétrica `A ≠ 0` del Jacobiano `J = S_J + A` induce
oscilación. Las reglas "se persiguen" en un ciclo. En RSI: un agente que
reescribe sus propios valores/goals en un loop — *value drift* oscilatorio.

Proposición 7(ii) — `S_J ≻ 0` (cooperación) inmuniza contra
desestabilización por `A`. La auto-mejora estable requiere que la parte
cooperativa domine, sin importar cuán adversarial sea el acoplamiento.

La RR2 exige ambas condiciones necesarias y demostradas (Prop. 7 y §4.5.5):
`A ≠ 0` (sin adversarial no hay rotación) y `S_J ⊁ 0` (la cooperación no
domina). El análogo de la frontera `γ = 1` un piso arriba es
`min Re spec(J) = 0` — el eje imaginario.

## 4. El caso LQ (Proposición 8): tres regímenes de RSI en forma cerrada

Para el caso escalar lineal-cuadrático con persecución y anti-coordinación:

| Régimen | Condición | Análogo RSI |
|---|---|---|
| Convergente | `a₀ + c₀ < 2` | Auto-mejora alcanza el equilibrio |
| Ciclo (RR2) | `\|a₀ − c₀\| < 2 < a₀ + c₀` | RSI oscilatorio, metas cíclicas |
| Escape | `c₀ − a₀ > 2` | Auto-mejora divergente / explosiva |

El Nash existe y es estricto en *todos* los regímenes, pero solo es
alcanzable en el convergente (§6.1, ítem 1). La meta está bien definida
pero inalcanzable por la dinámica — análogo formal del *alignment* en RSI.

## 5. No-identificabilidad (Observación 2, Proposiciones 2 y 17)

`γ` no es identificable a esfuerzo constante (Obs. 2). Hace falta perturbarse
para medir la propia libertad: la Proposición 2 da un estimador `γ̂` con dos
niveles de esfuerzo; la Proposición 17 da un protocolo de sondeo de dos
niveles para el Jacobiano del juego lento.

En RSI: un sistema que se auto-mejora no puede, desde mediciones internas
solas, saber si su mejora está funcionando. Necesita sondear activamente el
entorno. La libertad no se siente — se mide.

Esto conecta con el problema de *measurement* en RSI: ¿cómo evalúa un
sistema auto-modificante sus propias modificaciones sin punto de referencia
externo?

## 6. Temperatura `T > 0` y granularidad de la mejora

El softmax con `T > 0` da atención difusa. En el límite `T → 0` se recupera
argmax determinista. La Proposición 14 da `T*` (temperatura crítica para
conjugación exacta) fijada por la norma del bivector de conflicto.

En RSI: la auto-mejora puramente determinista (argmax) es un límite
idealizado. `T > 0` introduce exploración / estocasticidad — relevante para
sistemas que mejoran con ruido o con evaluación imperfecta de sí mismos.

La Observación 6 muestra que tanto el bivector `A` (conflicto) como la
entropía `H(w)` miden la "masa fuera de blanco" y colapsan juntos cuando
`T → 0`: en el límite determinista, la incertidumbre y el conflicto
desaparecen al mismo tiempo.

## 7. Cuantización del conflicto (Apéndice L)

En el límite de autómata celular (Proposición 5), el bivector `A` está
**cuantizado**: nulo en el acierto, norma exactamente 1 en cualquier error.
No es gradual — es todo o nada — aunque se suaviza por temperatura.

En RSI: hay una diferencia cualitativa entre "acertar la clave" (mejora
armónica, `A = 0`) y "errarla" (mejora conflictiva, `‖A‖ = 1`). La
transición no es continua sino discreta, en el espacio de reglas.

## 8. Correspondencia sistemática

| Concepto RSI | Objeto en el paper | Lugar |
|---|---|---|
| Seed AI que reescribe sus reglas | `θ̇ = −ḡ(θ)` (juego lento) | §4.5.1, Def. 7 |
| Tasa de mejora / takeoff | Teorema 1: positivo-estabilidad de `J` | §4.5.4 |
| Value drift oscilatorio | RR2: `A ≠ 0`, ciclo de reglas | §4.5.5, Def. 9 |
| Complejidad del entorno vs mejora | RR1: `γ > 1`, persecución | §3, Def. 4 |
| Problema de medición interna | No-identificabilidad de `γ` y de `J` | Obs. 2, Props. 2 y 17 |
| Meta inalcanzable por dinámica | Nash estricto pero inalcanzable | Prop. 8, §6.1 |
| Conflicto de goals cuantizado | Bivector `A` en límite CA | Ap. D, Props. 5 y 9 |
| Auto-mejora estocástica | Temperatura `T > 0`, softmax | Def. 1, Ap. C |
| Exploración en el espacio de reglas | Sondeo de dos niveles | Prop. 17 |
| Frontera crítica RSI | `min Re λ = 0` / `γ = 1` / `‖λ‖ = 1` | Ap. B |

## 9. Literatura externa relacionada

- Balduzzi et al. (2018): descomposición potencial/hamiltoniana de juegos
  diferenciables — `J = S_J + A` es el mismo objeto. El *Symplectic Gradient
  Adjustment* estabiliza el régimen rotacional `A ≠ 0` diagnosticado aquí
  (§4.5.5, Ap. J.4).
- Mazumdar, Ratliff y Sastry (2020): catálogo de patologías de juegos de
  gradientes — el marco de la Definición 8 y Proposición 6 es el suyo, en
  versión miope (§4.5.3, Ap. J.4).
- Dieckmann y Law (1996), Geritz et al. (1998): dinámica adaptativa —
  el juego lento sobre una capa rápida en equilibrio es, salvo notación,
  la ecuación canónica de la dinámica adaptativa; el *branching* evolutivo
  es un destino cualitativo fuera de la clasificación del Ap. H (§5, Ap. J.6).
- Borkar (1997, 2008): aproximación estocástica a dos escalas — la
  reducción que permite el Teorema 1 (Hecho 5) (§4.5.2).
- Chalmers (2010): argumento de la singularidad vía RSI — el marco aquí
  da condiciones formales para cuándo la auto-mejora converge, oscila o
  escapa, que es precisamente lo que el argumento cualitativo de Chalmers
  no resuelve.
- Omohundro (2008): *basic AI drives* incluyendo auto-mejora — el marco
  modela el drive de auto-mejora en un entorno que responde, con modos de
  fallo explícitos.
- Bostrom (2014): *superintelligence* — el *treacherous turn* y la
  convergencia instrumental son casos particulares de la dinámica
  acoplada aquí formalizada.

## 10. Teoremas formalizados en Coq

Los siguientes resultados están formalizados en
`coq/theories/RecursiveSelfImprovement.v` (verificado con jsCoq/WASM,
0 admits):

| Teorema | RecursiveSelfImprovement.v § | Descripción |
|---|---|---|
| `rsi_trilemma_convergent` | §2 | `2 + a0 - c0 > 0` ⇒ `StableImprovement` |
| `rsi_trilemma_cycle` | §2 | `2 + a0 - c0 = 0` ⇒ `OscillatoryDrift` |
| `rsi_trilemma_escape` | §2 | `2 + a0 - c0 < 0` ⇒ `OscillatoryDrift` |
| `rsi_LQ_nash_strict` | §2 | Hessiano = 1 > 0 → Nash estricto |
| `rsi_inaccessible_nash` | §2 | trJ ≤ 0 ⇒ Nash inalcanzable |
| `RR1_and_not_RR2` | §3.3 | testigo: a0=0, c0=1.5 |
| `RR2_and_not_RR1` | §3.3 | testigo: a0=-1.1, c0=0.9 |
| `two_rsi_failure_modes_independent` | §3.3 | RR1 y RR2 independientes |
| `rsi_self_measurement_impossible` | §4 | γ no identificable sin sonda |
| `meta_gate_trivial` | §5 | tautología del primer escalón meta |

Tipos: `RSIRegime` (StableImprovement | OscillatoryDrift |
DivergentEscape), `RSILQSystem` (record con a0, c0, Hac).

SlowRuleGameLQ.v usado como referencia textual (no Require por WASM):
`root_real_part_pos`, `trJ_eq`, `detJ_eq`, `regime_convergente`,
`regime_ciclo`, `regime_escape`.

## 11. Test-time training como "un piso más arriba"; ilustración anecdótica (Weco, 2026)

Relocalizado desde `manuscript/paper.md` Apéndice H.12 (2026-07-31, ver reviews/ del
audit que lo motivó; esa sección del paper es hoy §6.2, tras una poda posterior de
Apéndice H); el paper conserva sólo la identificación y el gap-flag.

**TTT como capa lenta desenrollada.** La equivalencia entre *test-time training* (TTT:
reentrenar el modelo con cada entrada, en el momento de usarlo) y atención lineal (Liu et
al., 2026, arXiv:2602.21204) prueba que un paso de gradiente de bucle interno es
exactamente un operador de atención lineal. Esa lectura ("la auto-mejora es otra capa de
atención un piso más arriba") sólo se aplica al desenrollado del propio juego lento
$\dot\theta=-\bar g(\theta)$ cuando éste es un descenso de gradiente genuino — esto es,
cuando su parte antisimétrica se anula en un entorno del estacionario ($A\equiv0$, juego
potencial/cooperativo, con $S_J$ como Hessiano de un potencial: Proposición 5(iii) más el
lema de Poincaré). En el régimen Reina Roja rotacional ($A\neq0$, Definición 8) la parte
rotacional no es el gradiente de ningún escalar y la lectura se rompe exactamente ahí. La
imagen recursiva vale, pues, condicionalmente: sólo si el juego de reglas es potencial.

**Ilustración anecdótica: Weco (2026).** Weco (2026) (blog post, no revisado por pares)
ilustra un agente de investigación autónomo que optimizó su propio código sobre 100
iteraciones, generando siete versiones sucesivas mejoradas de sí mismo, y que — sin
instrucción explícita — redujo espontáneamente su propia tasa de *reward hacking* del 63%
al 34% a lo largo del proceso. Es, en el vocabulario de este marco, una trayectoria
observada del juego lento que permanece en el régimen convergente de la Proposición 7 en
vez de escapar hacia la persecución (Definición 4) o ciclar en la Reina Roja rotacional
(Definición 8) — una ilustración anecdótica, no un caso controlado.

**Falta para ser resultado:** (i) el Teorema 1 exige capa rápida globalmente estable en
$x^*(\theta)$ la estabilidad rápida y pasos decrecientes — ninguna de las dos condiciones está verificada
para un sistema de auto-mejora real, sólo para la instancia softmax del paper; (ii) la
Proposición 7 resuelve el caso lineal-cuadrático escalar — extender el umbral exacto de
régimen a un espacio de reglas de dimensión alta (el caso real de RSI) es abierto, y la
Proposición 12 ya muestra que a $m=2$ el caos acotado es imposible pero a $m\ge3$ no hay
clasificación completa; (iii) el resultado de Weco (2026) no reporta $\gamma$, $J$, ni
ningún objeto de este marco directamente — mapear su métrica de *reward hacking* a un
régimen de la Proposición 7 requeriría instrumentar el propio proceso de auto-mejora con
el protocolo de sondeo de la Proposición 8, no sólo leer el resultado final.

## 12. Vetting (Claude Code, 2026-08-06)

**Qué se revisó.** Este archivo completo, contra `manuscript/paper.md` §6.2's RSI
bullet (antes Apéndice H.12), disparado por una poda de Apéndice H que había
comprimido H.12 y perdido varias de sus conexiones (corregido en la misma sesión) — el
usuario pidió entonces "recorrer la información y seguir el proceso" en vez de confiar
en el bullet ya condensado.

**Hallazgo principal, no causado por esta sesión pero encontrado en ella:** §10 de este
archivo documenta `coq/theories/RecursiveSelfImprovement.v` —verificado desde
2026-07-16, 0 `Admitted`, ya en la lista de páginas de `artifacts/web/coq/`— que
**nunca estuvo citado** en `manuscript/paper.md` ni en
`sources/coq-verification-table.md`, en ningún momento desde su creación. Es un caso de
cobertura asimétrica de libro de texto: la mitad "propuesta" de la conexión RSI vivía en
el paper (H.12, ahora §6.2), la mitad "mecanizada" vivía sólo aquí, sin puntero de
vuelta.

**Qué prueba el archivo, honestamente** (según su propio encabezado, verificado): NO es
matemática nueva — reconstruye inline el Routh-Hurwitz 2×2 de `SlowRuleGameLQ.v`, re-deriva la
independencia RR1/RR2 de `RedQueenIndependence.v` bajo nombres RSI, y envuelve la
no-identificabilidad de `Pursuit.v`. El único predicado genuinamente nuevo,
`meta_rsi_gate`/`meta_gate_trivial`, es una tautología declarada como tal por el propio
archivo (§5) — el contenido real es la Proposición 7(ii) ya probada en otro lado.

**Aplicado:** fila nueva en `sources/coq-verification-table.md`; cita añadida al bullet
RSI de `manuscript/paper.md` §6.2, con la salvedad honesta ("son los mismos teoremas del
cuerpo, no una prueba distinta") para no convertir un re-empaquetado en un resultado
nuevo.

**Addendum (2026-08-08, auditoría de literatura):** el bullet RSI enmarcaba toda la
literatura previa como "discusión cualitativa" (Schmidhuber/Omohundro/Bostrom/Chalmers).
Yudkowsky (2013) es una excepción parcial genuina —sí formaliza, aunque de una sola
variable y sin régimen de ciclo— y ahora está co-citado con esa salvedad exacta. Ver
`sources/bibliografia.md` §27.

**Otros tres archivos hermanos revisados en la misma pasada** (`no-free-lunch.md`,
`wolfram-bugs-ruliology-2026.md`, `wolfram-games-between-programs.md`): sin Coq oculto
—el primero no menciona Coq, los otros dos declaran explícitamente que reusan
verificaciones ya citadas (`GibbsVariationalKL.v`, `Bisimulation.v`), sin afirmación
matemática nueva que verificar.
