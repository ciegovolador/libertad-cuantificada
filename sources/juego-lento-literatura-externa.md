src: exploración (destilado y reubicado desde reviews/IDEAS_EXPLORATION.md, 2026-07-10)
title: El juego lento de reglas y su literatura externa — puentes no desarrollados
o/: Claude Code

# El juego lento de reglas (etapa 4) y su literatura externa

Complementa `sources/etapa-4-teorema.md` (el teorema en sí) con las conexiones a
literatura externa que comparten su forma exacta —dos jugadores, dos escalas de tiempo,
un Jacobiano del juego con parte simétrica/antisimétrica— y que el corpus no había
cruzado. Nada de esto está demostrado ni incorporado al paper salvo lo que §5 ítem 9
recoge como problema abierto declarado. Estatus: hipótesis de trabajo.

## 1. La descomposición de Bendixson `J=S_J+A` **es** la de Balduzzi 2018, no un análogo

Balduzzi et al. 2018 (*The Mechanics of n-Player Differentiable Games*, ya citado en
`bibliografia.md §19` y en paper §4.5.5) descompone el Jacobiano del juego en parte
**potencial** (tiene gradiente, hay ganador) y parte **hamiltoniana** (conservativa,
cicla). Es, símbolo a símbolo, `J = S_J + A` (Proposición 7). Consecuencia no explotada:
Balduzzi define el **Symplectic Gradient Adjustment (SGA)**, un algoritmo que estabiliza
precisamente el régimen rotacional `A≠0` que el proyecto diagnostica como patología (la
Reina Roja de reglas, Definición 9) sin ofrecer remedio. La "cura" ya está publicada.

**Acción concreta:** probar SGA sobre el juego LQ de Proposición 8 y ver si mueve el
umbral `c₀−a₀=2` de órbita cerrada a convergencia; reportarlo como primer mecanismo de
escape de la Reina Roja de reglas. Exportación recíproca: la lectura de *libertad* y la
caracterización Clifford `B_A` (Apéndice D) le dan a la literatura SGA un vocabulario
semántico que no tiene.

## 2. No-Free-Lunch sí restringe `S_J`: `S_J=0` ⇔ suma-cero ⇔ "nadie gana"

El paper (§5) usa NFL 1997 y las coevolutionary free lunches 2005 como encuadre suelto.
La conexión con `S_J` es cierta y estructural, no verbal: un juego con `J` puramente
antisimétrico (`S_J=0`, pura rotación) es el caso conservativo/suma-cero —órbitas
cerradas, nadie converge, nadie gana— exactamente el mundo NFL "sin ganador". Un
`S_J≠0` (componente potencial) crea un Nash estable **alcanzable**, un ganador, un free
lunch coevolutivo. **La descomposición `S_J+A` es literalmente "parte con almuerzo gratis
+ parte sin almuerzo"**: NFL no restringe cualquier `S_J`, pero la presencia de free
lunch coevolutivo es equivalente a `S_J` no nula (`tr S_J ≠ 0`, en general `S_J≠0`).

**Acción:** enunciarlo como observación en Apéndice D o §5, con Monderer–Shapley 1996
(juegos potenciales, `sources/bibliografia.md §21`) como ancla del lado "potencial".
Ver también `sources/no-free-lunch.md`, que hoy no menciona esta identificación.

## 3. La rotación por acoplamiento antisimétrico recurre en las dos escalas

`NUCLEO.md §5` insiste, con razón, en que la Reina Roja de reglas **no** es un `γ` un
piso más arriba (es el eje imaginario, no un escalar real). Pero eso oculta un paralelo
real: en la capa **rápida**, el Corolario 1 (§4.2) muestra que con `γ<0` —el campo
"ayuda", acoplamiento de signo opuesto— los autovalores `±√(ac)` se vuelven
**imaginarios** y el sistema **oscila**; con `γ<−1` escapa por sobre-corrección. Eso ya
es un régimen rotacional en la capa rápida, generado por acoplamiento de signo negativo.
La Reina Roja de reglas (rotación por `A≠0`, `B_A`) es el mismo fenómeno un piso arriba:
**la rotación aparece, en ambas escalas, cuando el acoplamiento es
antisimétrico/de signo cruzado** —`γ<0` abajo, `A≠0` arriba—; `B_A` es el análogo
operatorial exacto del hecho escalar "`γ<0` da autovalores imaginarios". Une §4.2 y
Apéndice D bajo un solo patrón, sin borrar la distinción escalar/eje-imaginario que ya
está bien hecha.

## 4. Dos Reinas Rojas con firma espectral opuesta, nunca tabuladas juntas

`γ>1` (Reina Roja de **meta**, escalar, autovalor **real** > 0, brecha que no cierra) y
la Reina Roja de **reglas** (rotacional, autovalores **complejos** cruzando el eje
imaginario, ciclo) comparten nombre y son fenómenos matemáticamente ajenos: una es
no-alcanzabilidad monótona, la otra es oscilación conservativa. `NUCLEO.md §5` advierte
que no son "un piso más arriba" una de otra, pero nunca las pone lado a lado. Una
micro-tabla que separe "Reina Roja monótona (cautiverio, `γ>1`, λ real)" de "Reina Roja
rotacional (autonomía inquieta, `A≠0`, λ imaginaria)" sería una ganancia de claridad
directa.

## 5. El ciclo de reglas puntúa alto en continuación y bajo en meta

El marco trata el ciclo lento (umbral `c₀−a₀=2`) como inestabilidad, es decir malo. Pero
por la propia lógica del proyecto —"seguir jugando = juego infinito = lo más libre"
(`NUCLEO.md §5`), y el cañón/oscilador como continuación rica— un **ciclo acotado de
reglas es el juego infinito a nivel de regla**: las reglas nunca se congelan en un Nash,
siguen explorando para siempre. Usando los dos ejes propios del proyecto: el ciclo de
reglas es **baja libertad-de-meta** (nunca alcanza el Nash reducido, que sin embargo
existe y es estricto — la patología Mazumdar–Ratliff–Sastry de Prop. 8) y **alta
libertad-de-continuación** (adaptación perpetua, opcionalidad de regla máxima). El mismo
ciclo puntúa **opuesto** en las dos libertades — el paper hoy lo presenta unívocamente
como falla.

**Desarrollo sugerido:** una tabla 2×2 (meta × continuación) donde treadmill/Reina-Roja
de **meta** (escalar, `γ≥1`) es baja-baja (cautiverio genuino) pero la Reina Roja de
**reglas** (ciclo) es baja-meta/alta-continuación (autonomía inquieta, no muerte).
Distingue dos cosas que el vocabulario "Reina Roja" hoy funde.

## 6. Continuación rica exige `m≥3` dimensiones de regla

Proposición 15 (Poincaré–Bendixson: a `m=2` el caos acotado es imposible) está en el
paper como resultado técnico. Su consecuencia conceptual: si a `m=2` la dinámica lenta
sólo puede converger, ciclar neutralmente o escapar —nunca caos, nunca complejidad
marginal tipo Clase 4— entonces **el juego infinito en su forma más rica (borde del
caos, estructuras que computan) sólo puede alojarse con `m≥3` reglas**. Hay un umbral
mínimo de dimensión de la subjetividad para la libertad-de-continuación plena. Resuena
con la regla 110 (necesita vecindario suficientemente rico para ser universal) y con
Theocharis 1960 en Cournot (`m≥3 →` inestabilidad, ver §9 abajo).

**Qué compra:** una afirmación falsable y limpia ("una regla de dos parámetros no puede
sostener el juego infinito rico"), un puente con `sources/tabla-periodica-extensiva.md`
(las celdas c-marginal/caos del bloque continuo requieren `m≥3`), y una predicción para
sistemas multi-agente (agentes con espacio de política demasiado pobre no exhiben
co-adaptación perpetua compleja, sólo convergen o ciclan).

## 7. El umbral de Prop. 8 es Hamiltoniano — parentesco con Lotka–Volterra

En `c₀−a₀=2`: `spec J = {±i√(2/D)}`, órbita cerrada exacta, período `2π√(D/2)`
(verificado a máquina, `reviews/MATH_AUDIT.md`). Autovalores puramente imaginarios + órbitas
cerradas + invariante conservado ⇒ el juego LQ en el umbral es un sistema
conservativo/Hamiltoniano, emparentado estructuralmente con **Lotka–Volterra**
depredador-presa (cuyo sistema clásico tiene órbitas cerradas neutras por ser
Hamiltoniano). Cadena: umbral LQ ⇒ conservativo ⇒ mismo tipo que LV ⇒ (a) se puede
importar el invariante conservado ("energía" del ciclo de reglas) como cantidad medible;
(b) la fragilidad conocida de LV (cualquier término disipativo destruye las órbitas
cerradas) predice que el umbral `c₀−a₀=2` es estructuralmente inestable —cualquier
`S_J≠0` lo vuelve espiral—, lo que ya coincide con Proposición 13
(`det J = det S_J + ‖B_A‖²`) pero da la *razón* profunda: la misma no-genericidad de las
órbitas cerradas de LV.

## 7b. Corolario 5 predice una ley de escala empírica testeable

`ω²(1−sgn(a₀c₀)ρ²)=2` (Corolario 5) con `ρ=√|a₀c₀|` dice que la frecuencia del ciclo de
reglas depende del radio espectral de la capa rápida, divergiendo como
`(1−ρ²)^{-1/2}` cuando `ρ→1`. Esto es una **predicción falsable para cualquier sistema de
dos agentes que aprende en dos escalas** (RL multiagente con actor rápido / meta-aprendizaje
lento; GAN con pasos de discriminador/generador desbalanceados): medir el radio de
contracción de la capa rápida `ρ` y el período de la oscilación lenta, y verificar el
escalamiento `período ∝ (1−ρ²)^{-1/2}` cerca del borde. Nadie lo enunció como predicción
experimental; es una firma cuantitativa concreta del acoplamiento entre escalas que hoy
vive sólo como identidad algebraica (§4.5.6 del paper).

## 8. Prop. 8 = Dirac-GAN; consensus optimization = añadir `S_J`

**✓ Rama *consensus optimization* aplicada a `paper.md` (2026-07-28, H.1).** Punto (b) de
abajo —"agregar `S_J≻0` es la misma cura que Proposición 13 describe"— se cerró:
en el filo exacto de Proposición 8, agregar `γJᵀJ` (el gradiente de
`½‖campo‖²`, simétrico, deja `A` intacto) hace `tr S_J'=γ‖J‖²_F>0` y mantiene
`det S_J'+‖B_A‖²>0` por continuidad — ambas condiciones de Proposición 13, luego la
órbita cerrada pasa a espiral convergente. La rama **SGA** de (b) sigue abierta —inyecta
un término desde `A` mismo, no se lee igual de Proposición 13—, igual que la validación
empírica en un GAN real. Ver `manuscript/paper.md` H.1 para el texto aplicado.

El juego LQ de Proposición 8 (P persigue, E evade, bilineal) es, término a término, el
**Dirac-GAN** de Mescheder, Geiger y Nowozin 2018, cuyo modelo mínimo tiene la misma
no-convergencia por autovalores imaginarios / órbita cerrada. Cadena: (a) Dirac-GAN es
el ejemplar **empírico ya estudiado** del ciclo de Prop. 8 — el proyecto puede citarlo
como instancia real, no juguete; (b) el estabilizador **consensus optimization**
(Mescheder et al. 2017) añade el gradiente de `½‖campo vectorial‖²`, que es
precisamente agregar una parte simétrica `S_J≻0` — la misma cura que Proposición 13
describe (`S_J` domina ⇒ converge) y que §1 identifica con SGA; (c) por tanto el criterio
exacto del proyecto —estabilización giroscópica `‖B_A‖>√(−det S_J)` cuando `S_J` es
silla— **es una predicción sobre cuándo un GAN converge**, testeable en Dirac-GAN y
variantes.

## 9. Precedentes económicos y evolutivos del umbral `m=2`/`m≥3`

- **Theocharis 1960** ("On the Stability of the Cournot Solution"): con *best-response*
  dinámico, el equilibrio de Cournot es estable con 2 firmas pero oscila/diverge con
  `m≥3`. Precedente de 1960, en teoría de juegos económica, del patrón que este proyecto
  rederiva vía Poincaré–Bendixson (§6 arriba). `problema-persecucion-destino-movil.md §5`
  ya cita el teorema de la telaraña (Kaldor); Theocharis es el vecino que falta.
- **Dinámica adaptativa** (Dieckmann–Law 1996, "canonical equation"; Geritz, Kisdi,
  Meszéna y Metz 1998, "evolutionarily singular strategies"): la ecuación canónica
  `θ̇ = k·∇(fitness)` con la capa ecológica rápida en equilibrio `x*(θ)` **es** la
  reducción de Borkar del proyecto `θ̇=−ḡ(θ)` con capa rápida en `x*(θ)` — el mismo
  objeto, derivado de forma independiente en biología matemática justo para el juego
  lento de reglas sobre una capa rápida, no sólo como el eslogan de Van Valen 1973 que
  el proyecto ya cita. Trae dos regalos que el proyecto no tiene: (a) la distinción entre
  **estabilidad de convergencia** (¿el gradiente lleva a la estrategia singular?) y
  **estabilidad evolutiva/ESS** (¿es invadible?) — dos condiciones de Jacobiano
  distintas, más finas que el criterio único de estabilidad local del Teorema 1; (b) el
  **branching evolutivo** (la estrategia se bifurca en dos), un destino cualitativo sin
  columna propia en `sources/tabla-periodica-extensiva.md`. Es, de todo este archivo, la
  importación externa de mayor rendimiento: convierte "Reina Roja de reglas" de analogía
  biológica citada en un puente riguroso a una literatura establecida, da una prueba
  falsable (¿el juego LQ exhibe *branching* al variar `(a₀,c₀)`?), y una columna nueva
  candidata en la tabla periódica.
- **Opponent shaping** (Foerster et al. 2018, LOLA; Letcher et al. 2019, SOS): Proposición
  12 prueba que **toda** la parte antisimétrica `A` proviene de `∂_θx*` —la sensibilidad
  del equilibrio rápido a las reglas del otro—; sin ella, `J` es simétrico y no hay
  rotación. Esa derivada es el objeto central del *opponent shaping*: LOLA y su versión
  consistente SOS modifican el aprendizaje incluyendo justamente el término de cómo el
  update propio mueve la política del otro — algoritmos que manipulan `A`
  deliberadamente (lo aumentan para *shaping*, o lo controlan en SOS, para estabilidad).
  Tercera cura candidata para la Reina Roja de reglas, junto con SGA (§1) y consensus
  optimization (§8). Exportación: la Proposición 17 (test de dos niveles que estima
  `∂_θx*` sondeando eje por eje) es un protocolo de *opponent modeling* con una lectura
  de identificabilidad que la literatura de shaping no formula así.

## Referencias verificadas de este archivo

Ver `sources/bibliografia.md §21` para las entradas completas: Balduzzi et al. 2018
(ya en §19), Dieckmann y Law 1996, Geritz et al. 1998, Foerster et al. 2018, Letcher et
al. 2019, Theocharis 1960, Monderer y Shapley 1996, Mescheder et al. 2017, Mescheder et
al. 2018. Recogido parcialmente en `manuscript/paper.md` §5 ítem 9 (problema abierto) y
en `NUCLEO.md §12`.
