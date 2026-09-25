src: investigación propia (Claude Code, sesión 2026-08-28, pedido directo del usuario:
  "explore two questions that trigger the roadmap again 1) how can either p or E modify
  coupling")
title: Agencia del jugador dentro del marco existente — qué perillas de acoplamiento
  tiene cada jugador SIN rediseñar Definición 1/7, y si mover esas perillas cambia el
  resultado del juego (conectado con Corolario 2bis, cerrado hoy)
o/: Claude Code (sesión 2026-08-28, fork de exploración)

# Contexto y alcance

Distinto de `sources/coupling-modification-exploration-2026-08-28.md` (que exploró cinco
rediseños del MARCO — qué podría cambiar el diseñador). Esta pregunta es sobre AGENCIA: qué
puede hacer un jugador P o E, unilateralmente, usando sólo los grados de libertad que
Definición 1/7 ya le dan ($W_q^X,W_k^X,W_v^X,T$), sin cambiar la regla del juego. Basado en
una relectura directa de `paper.md:163-176` (Definición 1) y `paper.md:2661-2689`
(Definición 7) — no en memoria de sesión.

Hecho estructural clave: $\theta_X=(W_q^X,W_k^X,W_v^X)$ son las variables que la capa
LENTA aprende vía gradiente; $T$ NO está en $\theta_X$ — es un hiperparámetro exógeno, fijo,
elegido una vez, no tocado por la dinámica de descenso.

# 1. Perillas que un jugador ya tiene, hoy, sin rediseño

**$T_X\to\infty$ o $\|W_k^X\|\to0$ son la MISMA perilla.** $\alpha_i=(W_qp)^\top(W_ke_i)$
sólo importa a través de $\alpha_i/T$ — escalar $W_k\to cW_k$ con $c\to0$ es
asintóticamente equivalente a $T\to\infty$: ambos empujan $w_i\to1/R$ (pesos uniformes),
independientemente de qué región $e_i$ tenga. Esto es una identidad barata pero real, no
señalada en el paper.

**Pero uniformar los pesos NO mata todo el acoplamiento — sólo un canal.**
$b=\sum_i w_i V_i$ depende de $e_j$ por DOS vías independientes: (a) $w_i$ depende de $e_j$
vía $\alpha_j=(W_qp)^\top(W_ke_j)$ — el canal de **enrutamiento selectivo** (qué región
gana atención); (b) $V_j=W_ve_j$ depende de $e_j$ directamente — el canal de **paso de
valor directo** (qué devuelve la región, una vez atendida). Subir $T$ o achicar $W_k$ mata
(a) (a $T\to\infty$, $w_i\to1/R$ para toda región, así que CUÁL región cambió deja de
importar) pero NO mata (b): si $e_j$ cambia, $V_j=W_ve_j$ cambia con él, y ese cambio sigue
entrando en $b$ con peso $\approx1/R$, sólo diluido, no eliminado. Simétricamente, achicar
$W_v^X\to0$ mata (b) pero no (a) — el enrutamiento (a quién presta atención) queda intacto,
pero lo que devuelve cada región ya no importa. **Son dos perillas INDEPENDIENTES, cada una
apagando un canal distinto** — un hallazgo estructural limpio, no señalado explícitamente
en el paper (Observación 1/Definición 1 los mencionan como partes de la fórmula, pero
nunca como "dos canales de acoplamiento separables").

**Relevante y ya probado**: Observación 5 (`paper.md:2684-2689`,
`coq/theories/Observacion5GradWvZero.v`, cerrado hoy mismo) — $\nabla_{W_v^X}\mathcal
F_X=0$ significa que $W_v$ NUNCA se mueve por la dinámica lenta por sí sola. Así que la
perilla de "matar el canal (b)" es una elección ESTÁTICA del jugador (parte de su
inicialización), no algo que emerja o se erosione jugando — a diferencia de $W_k$, que SÍ
está siendo aprendido activamente por el descenso lento, así que un jugador que quiera
mantener $W_k$ chico tiene que resistir activamente el propio gradiente de su energía
libre, no sólo elegirlo una vez.

# 2. Lo que NO es una perilla unilateral (o lo es sólo a medias)

**Retardo (delay), de `coupling-modification-exploration-2026-08-28.md` §2(c)**:
Definición 7 lee el estado ACTUAL del otro (`x` en el instante `t`) por construcción — un
jugador no puede literalmente cambiar CUÁNDO el marco lo observa. Pero SÍ podría
auto-imponerse un suavizado interno: definir su propio $\tilde e_j^t:=\rho\tilde
e_j^{t-1}+(1-\rho)e_j^t$ (una media móvil exponencial) y atender a $\tilde e_j$ en vez del
$e_j$ crudo. Esto es unilateral, no necesita cooperación del otro jugador — pero es
distinto del retardo DISCRETO de `DelayedCouplingLQ.v` (leer literalmente $k$ pasos atrás)
y técnicamente redefine $\mathcal F_X$ en sí (ya no es exactamente la fórmula que
Definición 7 escribe) — un "sí, con asterisco": alcanzable en espíritu, no literalmente
dentro de la Definición 7 tal como está escrita hoy.

**Gradiente no-miope (Corolario 2bis, `paper.md:3060-3086`)**: ¿es la propia elección de un
jugador? NO unilateralmente, al menos no exactamente. El término de corrección necesita
$\partial_{\theta_X}x^*=(I-D_xF)^{-1}D_\theta F$ (Lema 2(i)) — y $D_xF$ es una propiedad
del mapa rápido ACOPLADO completo, depende de las matrices de AMBOS jugadores a la vez
(Lema 2(ii) da los bloques cruzados exactamente por esto). Un jugador no puede calcular su
propio término no-miope sin conocer (o estimar) las matrices del otro. **Pero el marco ya
tiene el mecanismo para estimarlo sin conocerlas literalmente**: la Proposición 10 (test de
dos niveles, sondear $\theta$ eje por eje, dejar reequilibrar la capa rápida, estimador de
diferencias finitas $\hat\Sigma\to\hat A\to\hat B_A$ — fila 32 de
`sources/coq-verification-table.md`, `∅` no intentado en Coq) es EXACTAMENTE el mecanismo
por el cual un jugador podría aproximar empíricamente su propia corrección no-miope
sondeando cómo se mueve $x^*$ al perturbar su propia regla — sin necesitar las matrices
ajenas explícitamente. Conexión real con maquinaria ya existente del paper, no señalada
antes en este sentido.

# 3. La pregunta más filosa: ¿cambia el resultado?

**Sí, y ya está probado — sólo falta leerlo al revés.** En el caso LQ, $\alpha_{\text{fast}}$
es la pendiente propia de $P$ (qué tan fuerte reacciona $x_P$ a $x_E$ en la capa rápida) y
$\beta_{\text{fast}}$ la de $E$ — la reactividad de cada uno es, precisamente, su análogo
LQ de "cuán grande es $\|W_q^X W_k^{X\top}\|$" (§1, arriba): un jugador que achica su propia
lectura achica su propia pendiente. Corolario 2bis (`detJfull_neg_iff_region`,
`CouplingNonMyopicLQ.v`) ya caracteriza la región de silla: $\det J^{\text{full}}<0
\iff\alpha_{\text{fast}}<-1\lor\beta_{\text{fast}}>1$. Leído como regla de jugador, NO
como propiedad del sistema: **si $P$ mantiene $\alpha_{\text{fast}}\ge-1$ (no reacciona
demasiado fuerte, evasivamente, a $E$) y $E$ mantiene $\beta_{\text{fast}}\le1$
(simétricamente), NINGUNO de los dos dispara la silla — cada jugador tiene, unilateralmente,
un umbral propio que basta respetar para que el juego reducido no colapse en esa dirección,
sin necesitar cooperación ni conocer la pendiente del otro.** Esto es una relectura, no un
resultado nuevo — pero es exactamente la clase de "hecho utilizable por un jugador" que la
pregunta original pide, y se sigue directamente (contrapositivo) de lo ya cerrado hoy.

# 4. Ranking y próximo paso en Coq

1. **Más concreto y ya demostrado, sólo falta enunciarlo así**: la relectura de
   `detJfull_neg_iff_region` como regla unilateral (§3). Coq casi gratis:
   `Theorem safe_if_own_slope_bounded (a0 c0:R)(Hac:...)(Ha: a0>=-1)(Hc: c0<=1) : detJfull
   a0 c0 >= 0.` — es literalmente el contrapositivo de un teorema ya probado, un par de
   líneas. **Candidato más fuerte para la próxima sesión de Coq.**
2. **Estructuralmente limpio, no mecanizado**: la descomposición en dos canales
   independientes (enrutamiento vía $T$/$W_k$ vs. valor directo vía $W_v$), §1. Necesitaría
   diferenciar $b$ respecto a $e_j$ explícitamente (dos términos, uno con factor $1/T$ vía
   la identidad de fluctuación-disipación ya construida en
   `FluctuationDissipationGeneralDirection.v`, otro sin él) — tractable, no intentado.
3. **Más especulativo**: el auto-suavizado tipo EMA (§2) y la conexión con Proposición 10
   como mecanismo de sondeo para el no-miope (§2) — plausibles, bien fundados en maquinaria
   ya existente del paper, pero ninguno tiene todavía una derivación cerrada verificada a
   mano de la forma en que los ítems 1–2 sí la tienen.

No se tocó `manuscript/paper.md` ni ningún `coq/theories/*.v` — sólo investigación y
redacción, por directiva explícita de esta pasada.

## 5. Actualización, mismo día: ítem 1 cerrado

Tras un `calibration-check` posterior (usuario: "what's the best way to continue"), se
identificó el ítem 1 de arriba como el único trabajo genuinamente acotado que quedaba en
vuelo — no una recaída en cazar gaps, sino terminar algo ya casi hecho. Cerrado como
`unilateral_safety` en `coq/theories/CouplingNonMyopicLQ.v` — exactamente la línea
predicha arriba (`destruct`/`lra` sobre el contrapositivo), 0 `Admitted`, `check.sh`
código 0, compilado a la primera. Los ítems 2 y 3 siguen abiertos, sin tocar — son
undertakings genuinamente nuevos, no continuaciones, y se nombraron explícitamente como
tales (no como default de la próxima sesión) en el roadmap
(`sources/project-roadmap-2026-08-28.md` §2.3).

## 6. Actualización, mismo día: ítem 2 también cerrado

Usuario: "what about the two previous questions? use project skill to keep working" —
volviendo a esta exploración y a la didáctica, tras un pase conceptual intermedio.
Cerrado en `coq/theories/PlayerAgencyTwoChannels.v`: resultó ser MÁS SIMPLE que el
enfoque de diferenciación sugerido en §1 arriba — no un hecho de cálculo (∂b/∂e_j), sino
un hecho de independencia ESTRUCTURAL (los pesos $w$ nunca mencionan $W_v$ en su
fórmula) más un argumento de límite-como-hipótesis (pesos uniformes = límite idealizado
$T\to\infty$), evitando la maquinaria `Susc` por completo. `conducta_zero_if_Wv_zero`:
$W_v=0$ mata la conducta para cualquier $w$. `conducta_uniform_eq`/
`conducta_uniform_nonzero`: pesos uniformes preservan el canal de valor, sólo
reescalado. 0 `Admitted`, `check.sh` código 0, 3 `Qed`, compilado tras corregir un bug
genuino (confundí el índice de fila de la matriz `Wv k j` con el índice de región `Wv i
j` en el primer intento — capturado por el propio `check.sh`, no por revisión manual).
Ítem 3 (auto-suavizado EMA, conexión con Proposición 10) sigue abierto — más
especulativo, sin derivación cerrada todavía, no atacado en esta pasada.

## 7. Integración al paper, `source-integration` completo (mismo día)

Usuario: "follow the process, check implication, verify source and after that
integrate." Dos candidatos de este documento integrados.

**Paso 1 (conexiones/cobertura asimétrica)**: `Observación 5bis` es un caso limpio de
cobertura asimétrica — la propia Observación 5 ya dice "cómo consulta... no lo que
devuelve" en prosa, pero nunca lo precisa como afirmación matemática. `unilateral_safety`
es una relectura directa de `Corolario 2bis`, ya integrado — sin conexión nueva que
buscar, sólo un ángulo distinto del mismo hecho.

**Paso 2 (ubicación)**: `Observación 5bis` — inmediatamente después de Observación 5
(`paper.md:2684-2689`), antes de "la estabilidad rápida" — mismo K, sin dependencia hacia adelante.
`unilateral_safety` — como oración de cierre dentro del propio párrafo de `Corolario
2bis` (`paper.md:3060-3087`), no como resultado numerado nuevo — evita deuda de
numeración (STYLE_GUIDE §XVI) para un hallazgo que es literalmente el contrapositivo de
algo ya enunciado ahí mismo.

**Paso 4 (rigor)**: ambos usan exactamente los objetos ya definidos por el paper
(`Definición 1`: $W_q,W_k,W_v,T,e_j$; `Proposición 9`: $\alpha_{\text{fast}},
\beta_{\text{fast}}$) — sin cambio de categoría ni de dirección de implicación.

**Paso 5 (Coq)**: `PlayerAgencyTwoChannels.v` recompilado esta sesión antes de escribir
prosa — exit 0, 3 `Qed`, 0 `Admitted`. `unilateral_safety` (dentro de
`CouplingNonMyopicLQ.v`) ídem, ya verificado en el pase anterior.

**Paso 6 (integración)**: `Observación 5bis` — **add**, bloque numerado nuevo (no una
extensión de tabla/lista existente, merece su propio enunciado dado que tiene dos
teoremas detrás, no una frase). `unilateral_safety` — **integrate**, extiende el propio
párrafo de `Corolario 2bis` sin bloque nuevo.

**Actualizado**: `sources/coq-verification-table.md` (fila nueva para Observación 5bis),
§6.4 (conteo recalculado en fresco — `ls`/`wc -l`, no compuesto sobre el número previo —
91 teorías, 21558 líneas; "5bis" añadido a la lista **⊢**). `tests/
test_coq_table_drift.py` pasa.
