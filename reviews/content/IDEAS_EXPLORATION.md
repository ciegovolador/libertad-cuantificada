src: exploración intelectual abierta (una sola sesión sobre todo el corpus)
title: Ideas, conexiones perdidas e implicaciones no escritas
o/: Claude Code (lectura completa de sources/ + paper + mapas, 2026-07-10)

# Exploración: lo que el corpus implica y todavía no dice

Esta nota es lo contrario de una auditoría. Leído todo el material de una sola sentada
—las 27 fuentes, `NUCLEO.md`, `MAPA_CONCEPTUAL.md`, `manuscript/paper.md` y los baselines
`ideas_main.md`/`improvement_report.md`— aparecen conexiones que ningún documento enuncia
porque el corpus se construyó incrementalmente, sesión por sesión. Aquí van, con segundo y
tercer orden: no "X está definido", sino "X y Y son el mismo objeto, y si lo son, entonces
Z". Cada entrada es accionable: una proposición para intentar probar, un paper concreto que
leer y comparar, o un experimento que correr. **No repito** la lista de problemas abiertos
del paper §5 ni los ítems de `ideas_main.md` salvo cuando los llevo a un lugar que esas
listas no alcanzan. Estatus honesto: nada de esto está demostrado; son hipótesis de trabajo
priorizadas por lo sorprendente y lo bien fundado.

---

## Conexiones perdidas

### C1. La descomposición de Bendixson `J=S_J+A` **es** la descomposición potencial/Hamiltoniana de Balduzzi 2018 — y su cura de la Reina Roja ya existe

Balduzzi et al. 2018 (*The Mechanics of n-Player Differentiable Games*) está **citado** en
`bibliografia.md §19` pero el corpus nunca hace la identificación: su descomposición del
Jacobiano del juego en parte simétrica (juego **potencial**, tiene gradiente/ganador) más
parte antisimétrica (juego **Hamiltoniano**, conservativo, cicla) es exactamente el
`J = S_J + A` de Bendixson del Apéndice D. La consecuencia que nadie sacó: Balduzzi define el
**Symplectic Gradient Adjustment (SGA)**, un algoritmo que *estabiliza* precisamente el
régimen rotacional `A≠0` que el proyecto identifica como patología (la Reina Roja de reglas,
Def. 9). Es decir: **la "cura" de la Reina Roja de reglas ya está publicada** y el proyecto
puede importarla directamente como resultado positivo (hasta ahora la Reina Roja de reglas se
enuncia como diagnóstico sin remedio). Acción concreta: probar que SGA aplicado al juego LQ
de Prop. 8 lleva el umbral `c₀−a₀=2` de órbita cerrada a convergencia, y reportar el
resultado como el primer *mecanismo de escape* de la Reina Roja de reglas. Exportación
recíproca: la lectura de *libertad* y la caracterización Clifford `B_A` le dan a la literatura
SGA un vocabulario semántico que no tiene.

### C2. No-Free-Lunch **sí** restringe `S_J`: `S_J=0` ⇔ juego de suma cero ⇔ "nadie gana" ⇔ ciclo

El paper (§5) usa NFL 1997 (ninguna `S` universalmente mejor) y coevolutionary free lunches
2005 (en self-play sí hay ganadores) como encuadre suelto. La conexión con `S_J`, que el
prompt sospechaba y que resulta cierta: un juego con `J` **puramente antisimétrico** (`S_J=0`,
pura rotación) es el caso conservativo/suma-cero —órbitas cerradas, **nadie converge, nadie
gana**—, que es exactamente el mundo NFL "sin ganador". Un `S_J≠0` (componente potencial) es
lo que crea un Nash estable **alcanzable** = un ganador = un *free lunch* coevolutivo. Por
tanto **la descomposición de Bendixson `S_J+A` es literalmente la descomposición "parte con
almuerzo gratis (`S_J`, potencial) + parte sin almuerzo (`A`, rotacional/suma-cero)"**. Esto
convierte una analogía verbal en una identidad estructural y responde el ítem del prompt: NFL
no restringe cualquier `S_J`, pero la **presencia** de free lunch coevolutivo es equivalente a
`tr S_J ≠ 0` / `S_J` no nula. Acción: enunciarlo como observación en el Apéndice D o §5, con
Monderer–Shapley 1996 (juegos potenciales) como ancla del lado "potencial".

### C3. La rotación por acoplamiento "negativo/antisimétrico" recurre en las dos escalas y nadie la nombra como un patrón

`NUCLEO.md §5` insiste, con razón, en que la Reina Roja de reglas **no** es un `γ` un piso más
arriba (es el eje imaginario, no un escalar real). Pero eso oculta un paralelo real: en la
capa **rápida**, el Corolario 1 (§4.2, `tabla-periodica-extensiva.md §5`) muestra que con
`γ<0` —el campo "ayuda", acoplamiento de signo opuesto— los autovalores `±√(ac)` se vuelven
**imaginarios** y el sistema **oscila**; con `γ<−1` escapa por sobre-corrección. Eso **ya es**
un régimen rotacional en la capa rápida, generado por acoplamiento de signo negativo. La Reina
Roja de reglas (rotación por `A≠0`, `B_A`) es el mismo fenómeno un piso arriba. La conexión
perdida: **la rotación aparece, en ambas escalas, cuando el acoplamiento es antisimétrico/de
signo cruzado** —`γ<0` abajo, `A≠0` arriba—; `B_A` es el análogo operatorial exacto del hecho
escalar "`γ<0` da autovalores imaginarios". Enunciarlo unifica §4.2 y el Apéndice D bajo un
solo patrón, sin borrar la distinción escalar/eje-imaginario que ya está bien hecha.

### C4. `S_J` tiene tres papeles no reconocidos como el mismo objeto — y uno de ellos es la no-normalidad de `caso-autovector-y-general.md`

La parte simétrica `S_J` aparece tres veces en el corpus sin que se note que es la misma
cantidad: (i) la cota de Bendixson `Re λ ∈ [λ_min(S_J), λ_max(S_J)]` (Prop. 7); (ii) la
**reactividad** = crecimiento transitorio en un entorno contractivo, que `caso-autovector-y-general.md §2`
describe cualitativamente ("una persona puede amplificarse un tiempo en un entorno
contractivo, aunque todos los `|λ|<1`, por no-normalidad") — en ecología eso tiene nombre y
número: la **reactividad de Neubert–Caswell 1997** *es* `λ_max(S_J)`; (iii) el "juego
potencial" de C1/C2. La conexión perdida más jugosa: el hilo de la **no-normalidad**
(`caso-autovector`, SVD, crecimiento transitorio) y el hilo de **Bendixson** (Apéndice D) son
el mismo, atados por `S_J`. La reactividad `λ_max(S_J)>0` cuantifica exactamente la
amplificación transitoria que hoy está sólo como prosa. Acción: importar Neubert–Caswell 1997
como la medida precisa de "crecimiento transitorio" y conectar explícitamente `caso-autovector §2`
con Prop. 7.

### C5. El bivector de Clifford (Ap. D) y la codificación predictiva (Ap. C) se tocan por el **rotor**, no sólo por "ambos hablan de error"

El prompt pregunta si el bivector tiene relación con la lectura predictiva más allá de la
cita. La tiene, y es específica del álgebra geométrica: en Clifford un bivector `B` **genera**
una rotación vía la exponencial `e^B` (rotor). La valencia multivector es `α_mv = ⟨N,C⟩ +
N∧C` (Def. 10): el grado 0 es alineamiento prior↔dato, el grado 2 `N∧C` es el error
**orientado**. En codificación predictiva minimizar la sorpresa = alinear el prior `N` con el
dato `C`; en lenguaje Clifford **esa alineación es exactamente aplicar el rotor generado por
el bivector de conflicto `N∧C`**. Es decir: el paso de actualización predictiva *es* la
rotación que el bivector genera, y minimizar `‖N∧C‖` = llevar el rotor a la identidad. Ningún
documento dice que la actualización de codificación predictiva del Apéndice C se lee como el
rotor del bivector del Apéndice D. Acción: una observación en D.1 o C que exhiba
`N_{t+1} = e^{-η N∧C} N_t` (o su linealización) como el paso predictivo, cerrando el puente C↔D
que hoy es sólo temático.

### C6. Empoderamiento, auto-identificabilidad de la regla y "continuación rica" son la misma exigencia: **variación propia persistente**

Tres hilos que viven en archivos distintos y describen la misma condición sin cruzarse:
(i) `aprendisaje-reglas-conway.md` — un *still life* no puede aprender su propia regla porque
no varía (= no-identificabilidad de la Obs. 2, sin excitación persistente); (ii) `complejidad-combinatoria.md §4b`
+ Observación 8 — empoderamiento `𝔈 = H(w)`, que se anula sin variación de conducta; (iii)
`NUCLEO.md §5` — la continuación "más rica" es la del oscilador/`|λ|=1` no trivial. Los tres
piden lo mismo: **variación propia persistente**. La consecuencia no escrita: un *still life*
**maximiza la supervivencia** (`|λ|=1`, punto fijo eterno) pero tiene `𝔈=0`, no puede
conocer su propia regla y su continuación es **trivial**; un *glider* sobrevive **y** varía →
`𝔈>0`, puede identificar su regla, continuación **rica**. Entonces **libertad-de-continuación
(supervivencia) y empoderamiento/auto-conocimiento están desacoplados**: entre los
sobrevivientes `|λ|=1` hay una sub-distinción que el marco nunca dibujó (still-life ciego y
sin poder vs. glider empoderado y auto-legible). Acción: agregar esa sub-partición del filo
`|λ|=1` —"continuación trivial vs. rica" = "`𝔈=0` vs `𝔈>0`" = "auto-opaca vs auto-legible"—
como observación; unifica tres notas.

---

## Ideas que merecen desarrollo

### D1. La biología de la Reina Roja ya tiene su matemática exacta: **dinámica adaptativa** (importar, no reinventar)

El proyecto cita a Van Valen 1973 como el **eslogan** ("correr para quedarse en el lugar")
pero **no** la maquinaria formal que la biología matemática construyó justo para el juego
lento de reglas sobre una capa rápida: la **dinámica adaptativa** (Dieckmann–Law 1996,
"canonical equation"; Geritz, Kisdi, Meszéna, Metz 1998, "evolutionarily singular
strategies"). Su ecuación canónica `θ̇ = k·∇(fitness)` con la capa ecológica rápida en
equilibrio `x*(θ)` **es** la reducción de Borkar del proyecto `θ̇ = −ḡ(θ)` con capa rápida en
`x*(θ)` — el mismo objeto, derivado de forma independiente en biología. Y trae dos regalos que
el proyecto no tiene: (a) la distinción entre **estabilidad de convergencia** (¿el gradiente
lleva a la estrategia singular?) y **estabilidad evolutiva/ESS** (¿es invadible?), que son
**dos** condiciones de Jacobiano distintas —exactamente la clase de sutileza
`Re λ`/simétrico-vs-antisimétrico que el Apéndice D maneja artesanalmente—; (b) el
**branching evolutivo** (la estrategia se bifurca en dos), un destino cualitativo que la tabla
periódica del proyecto **no tiene columna para él** y que es un candidato real para un régimen
nuevo. Qué compra: convierte "Reina Roja de reglas" de analogía biológica citada en un puente
riguroso a una literatura establecida; da una falsable prueba (¿el juego LQ exhibe branching
al variar `(a₀,c₀)`?); y potencialmente una **columna nueva** en la tabla periódica
(bifurcación de estrategia). Papers a leer y comparar entrada por entrada: Dieckmann–Law 1996
(*J. Math. Biol.* 34), Geritz et al. 1998 (*Evol. Ecol.* 12). Esta es, a mi juicio, la
conexión externa de mayor rendimiento de todo el corpus.

### D2. El ciclo de la Reina Roja de reglas puntúa **alto** en libertad-de-continuación y **bajo** en libertad-de-meta — usando los dos ejes propios del proyecto

El marco trata el ciclo lento (Reina Roja de reglas, umbral `c₀−a₀=2`) como inestabilidad
(malo). Pero por la propia lógica del proyecto —"seguir jugando = juego infinito = lo más
libre" (`NUCLEO.md §5`), y el cañón/oscilador como continuación rica— un **ciclo acotado de
reglas es el juego infinito a nivel de regla**: las reglas nunca se congelan en un Nash, siguen
explorando para siempre. La síntesis de tercer orden, que usa los dos ejes que el proyecto ya
tiene: el ciclo de reglas es **baja libertad-de-meta** (nunca *alcanza* el Nash reducido, que
sin embargo existe y es estricto — la patología Mazumdar–Ratliff–Sastry de Prop. 8) y **alta
libertad-de-continuación** (adaptación perpetua, opcionalidad de regla máxima). El mismo ciclo
puntúa **opuesto** en las dos libertades. El paper nunca dice que la Reina Roja de reglas cae
en cuadrantes opuestos de sus propios dos ejes; hoy la presenta unívocamente como falla.
Desarrollarlo: una tabla 2×2 (meta × continuación) donde treadmill/Reina-Roja de **meta**
(escalar, `γ≥1`) es baja-baja (cautiverio genuino) pero la Reina Roja de **reglas** (ciclo) es
baja-meta/alta-continuación (autonomía inquieta, no muerte). Distingue dos cosas que el
vocabulario "Reina Roja" hoy funde.

### D3. La continuación **rica** (Clase 4, borde, cómputo universal) exige `m≥3` dimensiones de regla — corolario que nadie sacó de Prop. 15

Prop. 15 (Poincaré–Bendixson: a `m=2` el caos acotado es imposible) está en el paper como
resultado técnico. Su consecuencia conceptual no está dicha: si a `m=2` la dinámica lenta sólo
puede converger, ciclar neutralmente o escapar —nunca caos, nunca complejidad marginal tipo
Clase 4— entonces **el juego infinito en su forma más rica (borde del caos, estructuras que
computan) sólo puede alojarse con `m≥3` reglas**. Hay un **umbral mínimo de dimensión de la
subjetividad** para la libertad-de-continuación plena. Esto resuena con dos cosas del propio
corpus: la regla 110 necesita un vecindario suficientemente rico para ser universal, y
Theocharis 1960 en Cournot (ver X4) da `m≥3 →` inestabilidad. Qué compra: una afirmación
falsable y limpia ("una regla de dos parámetros no puede sostener el juego infinito rico"),
un puente con la tabla periódica (las celdas c-marginal/caos del bloque continuo requieren
`m≥3`), y una predicción para sistemas multi-agente (agentes con espacio de política
demasiado pobre no exhiben co-adaptación perpetua compleja, sólo convergen o ciclan).

### D4. Empoderamiento a **nivel de regla**, no sólo de estado — cierra el hueco entre `𝔈` y el juego de Nash

`𝔈 = max I(acción; estado futuro)` está definido sobre la capa rápida (estados). Pero el
proyecto tiene dos capas. El empoderamiento **de regla** —`I(cambio de regla; regla futura)`,
opcionalidad sobre la propia `S`— es el objeto natural para "seguir jugando" en la etapa 4, y
conecta con el análisis de Nash de forma directa: un Nash de reglas estable = `𝔈`-de-regla
**baja** (regla clavada), un ciclo Reina Roja = `𝔈`-de-regla **alta**. Esto responde el ítem
del prompt (¿`𝔈` conecta con el Nash reducido?) con un sí concreto y da un desarrollo real:
definir `𝔈_S` sobre el flujo lento, mostrar que se minimiza en los estacionarios de Prop. 6 y
se maximiza en las órbitas cerradas de Prop. 8. Es la versión cuantitativa de D2.

---

## Algo pasado por alto

### O1. La entropía intermedia es óptima en **tres** lugares y sólo se nombra en uno; el propio `T=√d` del softmax tiene su borde del caos

El corpus repite —Clase 4 (entropía intermedia = información mutua máxima),
`complejidad-combinatoria.md §5`, y el aviso "entropía ≠ complejidad"— que **la riqueza vive
en entropía intermedia, ni orden congelado ni ruido**. Pero nunca aplica esa moraleja al
parámetro que controla la entropía de la conducta directamente: la **temperatura del softmax
`T=√d`**. Si `H(w)→0` (T→0) es "conducta máximamente enfocada" pero también rincón frío/AC
duro/"certeza" (y en un extremo, `𝔈=0`), y `H(w)` máxima es ruido difuso, entonces por la
propia lógica del proyecto **debe existir un `T` (y por tanto un `d`) de borde del caos donde
la conducta es más rica** — cosa que el paper sólo enuncia para `Λ`, nunca para `T`. Tercer
orden: eso es una predicción sobre la **dimensión de cabeza `d`** de un transformer real, y
hay literatura empírica que la toca de frente: el *attention entropy collapse* (Zhai et al.
2023, "Stabilizing Transformer Training by Preventing Attention Entropy Collapse",
`σReparam`) muestra que cuando `H(w)→0` el entrenamiento **se desestabiliza** — evidencia
independiente de que el filo del softmax es real y no sólo metáfora. Para fijar el aparato de
entropía/información mutua/capacidad de canal que sostiene esta observación —y que el corpus
usa de forma dispersa entre Shannon 1948, Jaynes 1957 y la cota de empoderamiento de
Klyubin–Polani–Nehaniv— la referencia pedagógica más nítida y reciente es Pinkard y Waller
(2022), *A visual introduction to information theory*, arXiv:2206.07867: deriva entropía,
información mutua y capacidad de canal desde la probabilidad básica con intuición visual, sin
requisitos previos — útil como ancla introductoria a `H(w)`, `𝔈` y el techo `ln|alfabeto|`.
Acción: nombrar el patrón
"entropía intermedia óptima" como recurrente (tres instancias) y confrontar la fila `H(w)` del
Apéndice C con Zhai et al. 2023 como el análogo empírico del borde del caos en la capa rápida.

### O2. Hay **dos** Reinas Rojas cualitativamente distintas y el corpus no las tabula juntas

`γ>1` (Reina Roja de **meta**, escalar, autovalor **real** > 0, brecha que no cierra) y la
Reina Roja de **reglas** (rotacional, autovalores **complejos** cruzando el eje imaginario,
ciclo) comparten nombre y son fenómenos matemáticamente ajenos: una es no-alcanzabilidad
monótona, la otra es oscilación conservativa. El corpus las trata en secciones separadas y
`NUCLEO.md §5` advierte que no son "un piso más arriba" una de otra, pero **nunca las pone lado
a lado** para decir: *el nombre "Reina Roja" cubre dos regímenes con firma espectral opuesta
(real vs imaginaria) y consecuencias opuestas en las dos libertades* (ver D2). Es una
oportunidad de claridad: una micro-tabla que separe "Reina Roja monótona (cautiverio, `γ>1`,
λ real)" de "Reina Roja rotacional (autonomía inquieta, `A≠0`, λ imaginaria)".

### O3. Subir la escalera de memoria **es** ejercer libertad-de-meta sobre `C` — y eso liga computabilidad con la definición central

`NUCLEO.md §0` fija `C = harness = memoria externa`, y `bisimulacion.md §2` da la escalera:
memoria acotada → autómata finito; memoria no acotada → Turing-completo. Nadie conecta las dos
cosas con la definición de libertad: **extender el propio harness/contexto es actuar sobre `C`
= ejercer libertad-de-meta `1−γ`**, y hacerlo mueve al agente hacia arriba en la escalera de
memoria (finito → universal). Entonces la libertad-de-meta no es sólo "cambiar el mundo": en
su instancia computacional **es aumento de clase computacional** (más combinatoria de `C` =
más capacidades = literalmente más poder de cómputo). Tercer orden: un agente LLM que gana
herramientas/memoria está aumentando su `1−γ` sobre el harness de forma medible, y ese aumento
es el mismo eje que lo lleva de TC⁰ (precisión finita, Merrill–Sabharwal 2023) hacia
Turing-completitud. Convierte la escalera de memoria de curiosidad computacional en una
instancia cuantificable de la libertad central.

---

## Implicaciones de segundo/tercer orden

### I1. El umbral de Prop. 8 es un sistema **Hamiltoniano/conservativo** — con la estructura exacta de Lotka–Volterra

Prop. 8 en `c₀−a₀=2`: `spec J = {±i√(2/D)}`, órbita **cerrada exacta**, período
`2π√(D/2)`. Si es cierto (lo es, verificado a máquina), entonces **el juego LQ en el umbral es
un sistema conservativo/Hamiltoniano** (autovalores puramente imaginarios, órbitas cerradas,
invariante conservado) — y eso lo emparenta estructuralmente con **Lotka–Volterra
depredador-presa**, cuyo sistema clásico tiene exactamente órbitas cerradas neutras por ser
Hamiltoniano. Cadena: umbral LQ ⇒ conservativo ⇒ mismo tipo que LV ⇒ (a) el proyecto puede
importar el **invariante conservado** (la "energía" del ciclo de reglas) como cantidad
medible; (b) la fragilidad conocida de LV (cualquier término disipativo destruye las órbitas
cerradas) predice que el umbral `c₀−a₀=2` es **estructuralmente inestable** —cualquier `S_J≠0`
lo vuelve espiral—, lo que ya coincide con Prop. 13 (`det J = det S_J + ‖B_A‖²`) pero da la
*razón* profunda: es la misma no-genericidad de las órbitas cerradas de LV. Acción: exhibir el
invariante conservado del ciclo de Prop. 8 y citar la analogía Hamiltoniana/LV como el porqué
de que el umbral tenga medida nula.

### I2. Corolario 5 predice una **ley de escala empírica**: el período del ciclo lento diverge como `(1−ρ²)^{-1/2}` cuando la capa rápida se acerca a su borde

`ω²(1−sgn(a₀c₀)ρ²)=2` (Corolario 5) con `ρ=√|a₀c₀|` dice que la frecuencia del ciclo de reglas
depende del radio espectral de la capa rápida, divergiendo como `(1−ρ²)^{-1/2}` cuando `ρ→1`.
Segundo orden: **esto es una predicción falsable para cualquier sistema de dos agentes que
aprende en dos escalas** (multi-agent RL con actor rápido / meta-aprendizaje lento; GAN con
pasos de discriminador/generador desbalanceados). Medir el radio de contracción de la capa
rápida `ρ` y el período de la oscilación lenta, y verificar el escalamiento
`período ∝ (1−ρ²)^{-1/2}` cerca del borde. Nadie lo enunció como predicción experimental; es
una firma cuantitativa concreta del acoplamiento entre escalas que hoy vive sólo como
identidad algebraica. Es exactamente el tipo de "signatura testeable en sistemas reales de
dos agentes" que el prompt pedía.

### I3. Prop. 8 = **Dirac-GAN**; la cura de GANs (consensus optimization) = añadir `S_J`; el criterio giroscópico predice convergencia de GANs

El juego LQ de Prop. 8 (P persigue, E evade, bilineal) es, término a término, el **Dirac-GAN**
de Mescheder, Geiger, Nowozin 2018 ("Which Training Methods for GANs do actually Converge?"),
cuyo modelo mínimo tiene la misma no-convergencia por autovalores imaginarios / órbita
cerrada. Cadena de implicación: (a) Dirac-GAN es el ejemplar **empírico ya estudiado** del
ciclo de Prop. 8 — el proyecto puede citarlo como instancia real, no juguete; (b) el
estabilizador **consensus optimization** (Mescheder et al. 2017) añade el gradiente de
`½‖vector field‖²`, que es precisamente **agregar una parte simétrica `S_J≻0`** — la misma cura
que Prop. 13 describe (`S_J` domina ⇒ converge) y que C1 identifica con SGA; (c) por tanto el
criterio exacto del proyecto —estabilización giroscópica `‖B_A‖>√(−det S_J)` cuando `S_J` es
silla— **es una predicción sobre cuándo un GAN converge** que puede testearse en Dirac-GAN y
variantes. Tres papers (Mescheder 2017, 2018; y el consensus optimization) a comparar entrada
por entrada con Props. 8/13. Fuerte y accionable.

### I4. Si la Obs. 8 vale (`𝔈=H(w)`), entonces `<s>`/`</s>` y el bloqueo de atención comparten firma — y "certeza sin muerte" tiene un techo computable

Observación 8 distingue "certeza sin muerte" (`H(w)→0`, techo `𝔈>0`) de `</s>` (`H(w)→0`,
techo `𝔈=0`): ambas son `H(w)→0` pero difieren en el techo `ln #{V_i distintos}`. Tercer
orden: esto da un **criterio operacional para distinguir un agente enfocado-pero-vivo de uno
muerto** mirando no `H(w)` (que colapsa en ambos) sino la **cardinalidad del rango de valores
alcanzables** `#{V_i distintos}`. En un LLM real: dos estados con atención igualmente colapsada
(`H(w)→0`) son distinguibles por si el espacio de salidas sigue teniendo alfabeto (`𝔈>0`,
sigue vivo) o si colapsó a un punto (`𝔈=0`, `</s>`). Es una observabilidad concreta —cuenta el
soporte de `V`, no la entropía de `w`— que el ítem 8 de §5 (observabilidad) podría adoptar como
su primer diagnóstico medible. Conecta Ap. G (empoderamiento) con §5 (observabilidad), hoy
inconexos.

---

## Explotación cruzada de dominios

### X1. Opponent shaping / LOLA / Stable Opponent Shaping — el término `∂_θx*` que Prop. 12 aísla es lo que estos algoritmos explotan a propósito

Prop. 12 prueba que **toda** la parte antisimétrica `A` (y por tanto la Reina Roja de reglas)
proviene de `∂_θx*` —la sensibilidad del equilibrio rápido a las reglas del otro—; sin ella,
`J` es simétrico y no hay rotación. Esa derivada **es** el objeto central del *opponent
shaping*: LOLA (Foerster et al. 2018, "Learning with Opponent-Learning Awareness") y su
versión consistente SOS (Letcher et al. 2019, "Stable Opponent Shaping") modifican el
aprendizaje incluyendo justamente el término de cómo el update propio mueve la política del
otro. Qué importa el proyecto: LOLA/SOS son **algoritmos que manipulan `A` deliberadamente**
—lo aumentan (para shaping) o lo controlan (SOS, para estabilidad)—; SOS es otra cura
candidata de la Reina Roja de reglas (junto con SGA de C1 y consensus de I3). Qué exporta: la
Prop. 17 (test de dos niveles que estima `∂_θx*` sondeando eje por eje) **es un protocolo de
opponent modeling** con una lectura de identificabilidad que la literatura de shaping no
formula así. Papers: Foerster et al. 2018 (AAMAS), Letcher et al. 2019 (ICLR).

### X2. Dinámica adaptativa (Dieckmann–Law, Geritz) — ver D1; el import de mayor rendimiento

(Detallado en D1.) Concreto: la ecuación canónica de la dinámica adaptativa es la EDO lenta de
Borkar del proyecto; importar la doble condición de estabilidad (convergencia vs. ESS) y el
branching evolutivo como posible régimen/columna nueva. Dieckmann–Law 1996; Geritz et al.
1998. Le da a la "Reina Roja de reglas" el aparato riguroso de la Reina Roja **biológica real**
que el proyecto sólo cita como eslogan.

### X3. Reactividad ecológica (Neubert–Caswell 1997) — la medida exacta del crecimiento transitorio no-normal

(Ver C4.) `caso-autovector-y-general.md §2` describe crecimiento transitorio en entorno
contractivo (no-normalidad de la atención) sólo con palabras. Neubert & Caswell 1997
(*Ecology* 78) definen **reactividad** = `λ_max(½(J+Jᵀ)) = λ_max(S_J)`: la amplificación
instantánea máxima. Import directo: cuantifica el "amplificarse un tiempo aunque `|λ|<1`" y lo
ata a la misma `S_J` de Bendixson. Cero costo, cierra un hueco de rigor.

### X4. Economía de oligopolio: el problema de Theocharis (Cournot, `m≥3` inestable)

`problema-persecucion-destino-movil.md §5` ya cita el teorema de la telaraña (Kaldor). El
vecino que falta es **Theocharis 1960** ("On the Stability of the Cournot Solution"): con
best-response dinámico, el equilibrio de Cournot es estable con 2 firmas pero **oscila/diverge
con `m≥3`**. Es un precedente nombrado, de 1960, del resultado `m=2` dócil / `m≥3` salvaje que
el proyecto rederiva vía Poincaré–Bendixson (Prop. 15/16) y que fundamenta D3. Import:
Theocharis como ancla histórica y como el ejemplar económico de la barrera de dimensión;
sugiere además mirar la literatura de *learning in games* económica (Fudenberg–Levine) para el
puente best-response ↔ pseudo-gradiente.

### X5. Juegos potenciales vs. Hamiltonianos (Monderer–Shapley 1996) — el marco algebraico de C1/C2

Para sostener C1 y C2 con literatura: Monderer–Shapley 1996 (juegos potenciales, donde
best-response converge y hay función potencial = `S_J` puro) y la lectura Hamiltoniana de los
juegos de suma cero (`A` puro). La descomposición `J=S_J+A` del proyecto es la descomposición
potencial+Hamiltoniano de un juego diferencial; nombrarla así conecta con toda la teoría de
juegos-aprendizaje moderna (Balduzzi 2018, Letcher 2019) de un plumazo.

### X6. Colapso de entropía de atención (Zhai et al. 2023) — evidencia empírica del filo en `T`

(Ver O1.) Zhai et al. 2023 (ICML, `σReparam`) documentan que `H(w)→0` desestabiliza el
entrenamiento de transformers. Es la contraparte experimental de la afirmación teórica del
proyecto de que el rincón frío (`T→0`, AC duro) es un borde, no un óptimo: en un modelo que
**aprende** (etapa 4, capa lenta viva), colapsar la atención mata la dinámica. Comparar con la
lectura "AC duro = sombra congelada del flujo blando" (`regla-forma-el-puente-ca.md §5`): la
sombra congelada es, empíricamente, donde el aprendizaje se rompe.

---

## Coda: dos patrones recurrentes que el corpus nunca nombra como tales

1. **El split simétrico/antisimétrico es el objeto central en todas las escalas.** Aparece
   como: `α = ⟨N,C⟩` vs `N∧C` (valencia, Def. 10); `J = S_J + A` (reglas, Prop. 7); `κ =
   ⟨b^P,b^E⟩ + b^P∧b^E` (acoplamiento de conductas, Ap. E); "potencial vs Hamiltoniano" (C1);
   "free lunch vs no-free-lunch" (C2); "convergencia monótona vs rotación" (C3). El proyecto
   prueba varias de estas identidades por separado pero **nunca declara que el par
   simétrico/antisimétrico es *el* invariante estructural del marco entero** —el mismo split,
   en la valencia (grado 0/2), en el Jacobiano (S_J/A), en el acoplamiento (κ₀/κ₂), en la
   teoría de juegos (potencial/Hamiltoniano)—. Nombrarlo como el hilo conductor sería una
   contribución de encuadre a la altura de "las tres escalas del umbral crítico" (§5 del cuadro
   comparativo), que ya funcionó como organizador.

2. **Cada "muerte por congelamiento" tiene tres nombres inconexos:** sin excitación persistente
   (no-identificabilidad), `𝔈=0`/`H(w)→0` (empoderamiento nulo), `|λ|<1`/still-life
   (absorción). Y cada "vida rica" tiene tres: excitación persistente, `𝔈>0`, `|λ|=1` no
   trivial. El marco tiene tres vocabularios para el mismo eje congelado↔vivo y no los ha
   fusionado (ver C6/D4). Unificarlos daría una sola definición operacional de "estar vivo y
   jugando" con tres medidas equivalentes.
