# Hacia un criterio exacto, no sólo un ejemplo: la estabilidad rápida para atención aditiva, $N=2$,
resuelto por completo — y una analogía estructural genuina con $\gamma$

**Origen**: el usuario, tras revisar que ningún hallazgo previo cierra ni refuta la estabilidad rápida en
general, pide seguir afilando con el objetivo explícito de **cerrar la brecha o
refutarla del todo** — no quedarse en "un ejemplo la refuta". Este archivo generaliza el
contraejemplo de `puente-energia-hopfield-inestabilidad-punto-fijo.md` (válido sólo para $V_\pm=\pm1$) a
**todo** par de valores $V_+,V_-$, obteniendo un criterio necesario y suficiente completo
para $N=2$ — no una refutación total, sino el análogo exacto de Corolario 1 (la tabla de
$\gamma$) para la capa rápida.

**Estatus (actualizado tras chequeo adversarial)**: la derivación central (Caso A/B, la
dicotomía completa) sobrevivió intacta. Dos correcciones reales incorporadas: (i) un
caso degenerado sin cubrir ($V_+=V_-=0$, donde $b\equiv0$ y todo $p$ es punto fijo, no
"ninguno"), y (ii) la analogía con $\gamma$ necesitaba una precisión más fuerte —no es
sólo "marcos distintos", es una diferencia de categoría (dos agentes vs. sistema
autónomo de una sola variable) que la sección correspondiente ahora nombra
explícitamente. Coq del Caso B (estabilidad) — pendiente al escribir esto, hecho después
(`AttentionStabilityExactCriterionN2.v`, ver "Siguiente paso" ítem 2).

**Actualización (2026-07-28): el archivo ya no es sólo $N=2$.** La conjetura de
multiplicidad para $N\ge3$ que cerraba este archivo se resolvió en dos partes — el lema
de alternancia resultó ser un hecho elemental de análisis real, y se construyó una
instancia explícita ($N=3$) con multiplicidad real, verificada numéricamente. Ver
"$N\ge3$: la alternancia ya no es conjetura" más abajo. El título quedó desactualizado
por esa razón pero no se renombra el archivo a mitad de sesión — mismo criterio que el
proyecto ya usa para no romper referencias existentes.

## La generalización: $V_+,V_-$ libres, no fijos en $\pm1$

Con claves fijas $C_\pm=\pm1$ (normalización $W_q=W_k=1$, como en los archivos previos) y
valores generales $V_+,V_-\in\mathbb{R}$:
$$b(p) = \frac{V_++V_-}{2} + \frac{V_+-V_-}{2}\tanh(p/T), \qquad
\frac{db}{dp} = \frac{V_+-V_-}{2T}\big(1-\tanh^2(p/T)\big).$$

**Hecho clave, que no se había señalado antes**: como $1-\tanh^2(\cdot)\ge0$ siempre (con
igualdad sólo en el límite $p\to\pm\infty$), $db/dp$ tiene **signo constante** —el de
$V_+-V_-$— para todo $p$ finito. $b(p)$ es **monótona** en $p$: para $N=2$ no hay
ambigüedad de multiplicidad (a diferencia del caso general $N\ge3$ que Yun et al. 2020 ya
señala, citado en `gaps-demostrados.md`).

## El punto fijo: cuándo existe, y su tipo, en una sola pasada

$F(p)=p+\eta b(p)$ tiene punto fijo $p^*$ syss $b(p^*)=0$ syss
$\tanh(p^*/T)=\kappa:=-(V_++V_-)/(V_+-V_-)$, resoluble (con $p^*$ finito) syss
$|\kappa|<1$ syss $|V_++V_-|<|V_+-V_-|$ —la condición de **existencia**, **con una
excepción degenerada real, encontrada por chequeo adversarial**: cuando $V_+=V_-=0$,
$b(p)\equiv0$ para todo $p$ —**todo** $p$ es punto fijo, no "ninguno"—, y la fórmula
$|\kappa|<1$ (que divide por $V_+-V_-=0$) no cubre este caso; se excluye explícitamente
del criterio, que aplica para $V_+\neq V_-$ (el caso $V_+=V_-\neq0$, con $b$ constante
y no nula, sí está bien cubierto: $0<0$ es falso, correctamente "no existe")—.

**Unicidad, hecha explícita (el chequeo adversarial notó que quedaba implícita).** Para
$V_+\neq V_-$, $1-\tanh^2(p/T)>0$ estrictamente para todo $p$ finito, así que $b$ es
**estrictamente** monótona —no sólo "de signo constante"—: el punto fijo, cuando existe,
es **único**, no sólo "del mismo signo si hubiera varios". Esto cierra por completo la
pregunta de unicidad para $N=2$, sin excepciones adicionales.

En tal punto, $F'(p^*)=1+\eta\cdot\dfrac{V_+-V_-}{2T}(1-\kappa^2)$. Como
$db/dp$ tiene signo constante, **el signo de $F'(p^*)-1$ es exactamente el signo de
$V_+-V_-$**, sin excepción, para cualquier $p^*$ que exista:

- **Caso A ($V_+>V_-$): inestable, para todo $\eta>0$, todo $T>0$.**
  $F'(p^*)=1+(\text{positivo})>1$ siempre. Ningún ajuste de $\eta$ ni de $T$ arregla
  esto —es la generalización completa del contraejemplo anterior ($V_+=1,V_-=-1$ es sólo
  una instancia de este caso)—.
- **Caso B ($V_+<V_-$): estable, para $\eta$ suficientemente pequeño.**
  $F'(p^*)=1-\eta\cdot s$ con $s:=\dfrac{|V_+-V_-|}{2T}(1-\kappa^2)>0$. Estabilidad
  $|F'(p^*)|<1 \iff 0<\eta<2/s$. **Éste es el primer caso, en toda la investigación de
  esta sesión, donde reducir $\eta$ realmente ayuda** —en el Caso A y en el ejemplo
  original, ningún $\eta$ pequeño rescataba nada—.

**Conclusión — un criterio exacto, no una refutación total ni un cierre total.** Para
$N=2$, la estabilidad rápida —existencia y estabilidad local del punto fijo— se resuelve enteramente:
$$\text{la estabilidad rápida se cumple} \iff |V_++V_-|<|V_+-V_-| \ \land\ V_+<V_- \ \land\ 0<\eta<\frac{2}{s}.$$
Ni "siempre falla" ni "siempre se cumple": depende de una condición de **signo** (¿el
valor hacia el que empuja la atención cuando $p$ crece es mayor o menor que el que
empujaba antes?) y, sólo en el caso favorable, de una condición de **magnitud** en
$\eta$. Es exactamente la forma de Corolario 1 (la tabla de $\gamma$) — no un sí/no, un
mapa completo de regímenes.

## La analogía estructural con $\gamma$ (propuesta con cautela, no una identidad)

El Caso A/B se lee, en el vocabulario de §3, como una pregunta de **realimentación**: si
aumentar $p$ hace que la atención se desplace hacia un valor **mayor** ($V_+>V_-$), el
sistema se aleja de su propio punto de equilibrio —realimentación positiva, análoga a
$\gamma>1$ (el entorno empuja de vuelta más fuerte, agravando la brecha)—; si aumentar
$p$ desplaza la atención hacia un valor **menor** ($V_+<V_-$), el sistema se autocorrige
—análoga a $\gamma<1$—. **Esto es una analogía estructural (mismo tipo de lógica de
signos), no una identidad matemática entre $db/dp$ y $\gamma=u'(v)$** —son objetos
definidos en marcos distintos (persecución escalar §3 vs. atención §4.5), y el paper ya
advierte (línea 211, Nota de §2.2) contra colapsar capas de modelado distintas sin
derivarlo—.

**Precisión más fuerte, tras chequeo adversarial: la brecha entre ambos objetos no es
sólo "marcos distintos", es una diferencia de categoría real, no sólo de vocabulario.**
$\gamma=u'(v)$ es, por definición, un objeto de **dos agentes**: la derivada de la
respuesta del **otro** jugador (la meta) respecto al esfuerzo **propio**. $db/dp$ en Caso
A/B no tiene ningún segundo agente en absoluto —es la sensibilidad de un sistema
**autónomo** respecto a sí mismo, un mapa de punto fijo de una sola variable, sin
contraparte que reaccione—. La analogía de signos (realimentación que agrava vs. que
autocorrige) es real y útil como intuición, pero **no** hay, todavía, ninguna
construcción que identifique un "segundo agente" del lado de la atención con el que $db/dp$
pudiera jugar el papel de una respuesta ajena, análoga a $u(v)$. Sin esa pieza, la
analogía se queda en similitud de forma (misma lógica de signo, mismo tipo de umbral),
no en identidad de contenido. Se ofrece aquí como **candidato de investigación**, no como
resultado: si
existe una identificación real, sería la primera "por lo tanto" genuina entre el nivel de
persecución y el nivel de atención —más fuerte que cualquier otra cosa producida en esta
sesión—, pero se necesita mucho más trabajo (definir la curva de reacción equivalente
para la capa de atención, verificar que $db/dp$ en un punto fijo realmente juega el papel
de $u'(v)$ y no otro) antes de proponerlo como algo más que una observación de género —el
mismo tipo de precaución que ya descartó la unificación del segundo momento
(`retracted-findings/second-moment-unification-downgraded.md`).

## $N\ge3$: la alternancia ya no es conjetura — es un lema elemental, y hay una
instancia explícita con multiplicidad real (2026-07-28)

**Disparador.** El usuario pidió, explícitamente, seguir la línea de $N$ general para
la estabilidad rápida — este archivo ya marcaba la conjetura de alternancia como "el paso más valioso
pendiente". Se la revisó con cuidado en vez de dejarla como conjetura.

### El lema de alternancia (demostrado, sin hipótesis extra más allá de "cruce simple")

**Hecho, elemental, no específico de este problema.** Sea $f$ continua en un intervalo,
con dos ceros consecutivos $p_1^*<p_2^*$ (ningún cero de $f$ entre ambos) y ambos
**simples** ($f'(p_i^*)\neq0$, cruce transversal, no tangencial). Entonces
$\operatorname{sgn}f'(p_1^*)=-\operatorname{sgn}f'(p_2^*)$ — los cruces alternan
necesariamente. Prueba: entre $p_1^*$ y $p_2^*$, $f$ no se anula, así que por
continuidad tiene signo constante en $(p_1^*,p_2^*)$; ese signo es, a la vez, el signo
hacia el que $f$ **entra** desde $p_1^*$ y el signo desde el que $f$ **sale** hacia
$p_2^*$ — si $f$ sube en $p_1^*$ (pasa de $-$ a $+$), el intervalo es $+$, y para volver
a $0$ en $p_2^*$ manteniéndose $+$ justo antes, $f$ tiene que **bajar** ahí. No hace
falta genericidad ni ninguna estructura de este problema en particular: es continuidad
más transversalidad, nada más.

**Aplicado a $b(p)$:** con $F'(p^*)=1+\eta\,b'(p^*)$, estabilidad $\iff b'(p^*)<0$
(para $\eta$ chico). El lema de arriba dice: **si $b(p)=0$ tiene $k\ge2$ ceros simples
consecutivos, alternan estable/inestable** — nunca puede haber, con $k\ge2$, un único
punto globalmente estable. La "conjetura" de la sección anterior de este archivo era, en
realidad, un hecho de análisis real de un renglón — lo que faltaba no era demostrarlo,
era **notar que no hacía falta demostrar nada nuevo**.

### Lo que sí faltaba: ¿ocurre la multiplicidad? — instancia explícita, verificada
numéricamente

La pregunta real no cerrada era existencial: ¿hay una instancia con $k\ge2$? Sí, y una
simple. Extendiendo el patrón $C_\pm=\pm1$ con una tercera región en $C_0=0$: claves
$C=(-1,0,1)$, valores $V=(-1,10,-1)$, $T=1$:
$$b(p)=\frac{10-2\cosh(p)}{1+2\cosh(p)}.$$
$b(0)=8/3>0$; $b(p)\to-1$ cuando $p\to\pm\infty$ (el valor de la región extrema
dominante, como siempre). Como $b$ es par y $10-2\cosh(p)$ es estrictamente decreciente
en $|p|$, hay **exactamente dos** ceros, en $p^*=\pm\operatorname{arccosh}(5)\approx
\pm2.2924$ (verificado numéricamente: $b(2.2924)\approx4\times10^{-17}$, y el barrido
$p\in\{0,0.5,\dots,6\}$ confirma un único cambio de signo por lado, sin oscilación
extra). Por la simetría par de $b$ (luego impar de $b'$): en $p^*_+$, $b$ decrece
($b'<0$, **estable**); en $p^*_-=-p^*_+$, $b$ crece ($b'>0$, **inestable**) — alternancia
confirmada en esta instancia concreta, no sólo en el lema abstracto.

**Lo que esto cierra, con precisión.** Para $N\ge3$, la estabilidad rápida —que exige unicidad global,
no sólo estabilidad local— **falla** en esta instancia, y falla por la razón exacta que
la conjetura proponía: multiplicidad con alternancia, no ausencia de puntos estables.
Es una instancia, no un teorema de genericidad —no se afirma que *toda* configuración de
$N\ge3$ tenga multiplicidad, sólo que existe una configuración explícita que sí, cerrando
la pregunta de existencia del fenómeno—.

**Chequeo adversarial, en línea.** ¿Podría haber más de 2 ceros, invalidando el conteo?
No: $10-2\cosh(p)$ tiene la misma monotonía estricta que $\cosh$ en cada semieje, así
que el numerador cruza cero **una sola vez** por semieje; el denominador $1+2\cosh(p)>0$
nunca se anula, así que no introduce ceros ni polos espurios. ¿Es $V=(-1,10,-1)$ un caso
degenerado (como el $V_+=V_-=0$ que ya corrigió una revisión adversarial anterior en
este archivo)? No: $b$ no es idénticamente nula ni constante, y los tres valores son
distintos entre sí en al menos un par ($V_0\neq V_{\pm1}$), así que no colapsa a los
casos excepcionales ya catalogados arriba.

## Qué habilita esto — 2º y 3er orden (2026-07-28)

**2º orden: el basin boundary es un objeto nuevo, concreto, para lo que Apéndice B sólo
tenía un hueco abstracto.** La instancia $N=3$ no es sólo "dos puntos fijos" — tiene
estructura: $p^*_-$ (inestable) separa **dos destinos** para la dinámica
$p_{t+1}=p_t+\eta b(p_t)$: para $p_0<p^*_-$, $b<0$ ahí y $p_t\to-\infty$ (escape); para
$p_0>p^*_-$, $b>0$ hasta $p^*_+$ y converge (verificado numéricamente arriba: $b$
negativo justo debajo de $p^*_-$ y justo arriba de $p^*_+$, positivo en el medio). Es,
literalmente, un **umbral de bifurcación no lineal** —lo que Apéndice B nombra en
abstracto ("¿qué reemplaza a $|\lambda|$ lejos del punto fijo?") ahora tiene una
instancia explícita y computable, no sólo la promesa de que existe.

**3er orden: "2 es manso, $\ge3$ es salvaje" ya apareció antes en este mismo paper —
capa lenta (Proposición 15/H.6, Theocharis) — y ahora aparece independientemente en la
capa **rápida**.** Dos mecanismos matemáticos **distintos** (topología de flujos 2D,
Poincaré–Bendixson, para las reglas; conteo de raíces de $b(p)=0$ vía TVI, para la
atención) dan la misma forma cualitativa: con dos elementos (dos reglas, dos regiones)
el sistema no tiene espacio para comportarse mal; con tres o más, sí. **No es el mismo
teorema —cuidado de no repetir el error ya corregido con Kelvin-Tait-Chetaev
(`retracted-findings/gyroscopic-stabilization-named-theorem.md`)—, es el mismo patrón
cualitativo confirmado dos veces, en dos escalas del mismo marco de dos-escalas
temporales, por dos argumentos independientes.** Vale la pena nombrarlo así —tercera
instancia, no coincidencia— pero no fusionarlo en una sola afirmación matemática sin
demostrarlo.

**✓ Aplicado a `manuscript/paper.md` (2026-07-28), §4.5.9**, junto al hallazgo de
Theocharis: una nota de dos frases señalando que "$m=2$ manso / $m\ge3$ salvaje" tiene
ahora un análogo independiente en la capa rápida ($N=2$ monótono, Observación 9 /
$N\ge3$ multiplicidad, esta sección). Sin duplicar la derivación completa — sólo el
puntero.

## Dimensión general $d>1$ y el límite $N\to\infty$ (2026-07-28) — con una
autocorrección real en el medio

**Disparador.** El usuario preguntó explícitamente por $d$ general (no sólo $p$ escalar)
y por $N\to\infty$. Todo lo de arriba es $d=1$; esto extiende, con cuidado.

### Intento creativo, y por qué la primera versión estaba mal

Primer instinto: $b(p)=\sum_iw_i(p)V_i$ recuerda a $\nabla_p\log Z(p)$ de una familia
exponencial —y $\log Z$ es **convexo**, con Hessiano $=\mathrm{Cov}$, siempre semidefinido
positivo (SDP)—, lo que sugeriría que $Db(p)$ es SDP siempre, en cualquier $d$, cualquier
$N$. **Esto es falso en general, y el error se encuentra al escribir la fórmula
completa.** $\log Z(p)=\log\sum_i\exp(\langle W_qp,C_i\rangle/T)$ tiene gradiente
$\nabla_p\log Z=(1/T)W_q^\top\,\mathbb{E}_w[C]$ —la media de las **claves** $C$, no de
los **valores** $V$—. $b(p)=\mathbb{E}_w[V]$ es el gradiente de $\log Z$ **sólo si
$V=C$**. En general $V\neq C$ (mi propia instancia $N=3$ de arriba tiene
$V=(-1,10,-1)\neq C=(-1,0,1)$), y ahí $b$ no es el gradiente de nada convexo — es
exactamente por eso que esa instancia **sí** tiene un punto fijo estable (Db$<0$ en
$p^*_+$), lo que ya contradecía mi primera intuición antes de escribirla con cuidado.

### Lo que sí es cierto, en cualquier $d$ y cualquier $N$ (riguroso)

`FluctuationDissipation.v` (ya probado en Coq, **$N$ general**, caso escalar) da
$$\partial b/\partial N = (1/T)\,\mathrm{Cov}_w(V,C).$$
Esta fórmula —no una nueva— ya es la respuesta completa: $Db(p)$ es la covarianza
cruzada, ponderada por $w$, entre valores y claves. Dos casos, limpios:

- **Caso general $V\neq C$:** $\mathrm{Cov}_w(V,C)$ no tiene signo fijo —depende de la
  instancia—, exactamente lo que ya mostraban Casos A/B (`N=2`) y la multiplicidad
  (`N=3`). Nada nuevo que cerrar acá: es la misma fórmula, para cualquier $d$.
- **Caso especial, nuevo, $V=C$ ("autoatención pura", el valor de una región es su
  propia clave):** $\mathrm{Cov}_w(V,C)=\mathrm{Cov}_w(V,V)=\mathrm{Var}_w(V)$ —una
  matriz de covarianza genuina, **siempre semidefinida positiva**, en cualquier
  dimensión $d$, para cualquier $N$ (finito o el límite $N\to\infty$ de abajo). Por
  tanto $F'(p^*)=I+(\eta/T)\mathrm{Var}_w(V)$ tiene todos sus autovalores $\ge1$: **el
  punto fijo, si existe, nunca es un atractor genuino cuando $V=C$** — generaliza el
  Caso A de Observación 9 ($V_+>V_-$, siempre inestable) de "$N=2$, escalar, ese caso
  particular" a "$V=C$, cualquier $N$, cualquier $d$" — mismo mecanismo, ámbito mucho
  más amplio, ninguna herramienta nueva.

### El límite $N\to\infty$: no cambia la pregunta, sólo la aritmética

Con $N\to\infty$ y $(C_i,V_i)$ densificándose en una medida continua, $b(p)=\sum_iw_iV_i$
pasa a $b(p)=\int V(c)\,w_p(c)\,dc$ (un promedio bajo una medida de Gibbs inclinada por
$p$) — la misma fórmula de fluctuación-disipación vale con la suma reemplazada por una
integral, $Db(p)=(1/T)\mathrm{Cov}_{w_p}(V,C)$, sin cambiar de naturaleza. **$N\to\infty$
no es, por sí solo, un régimen cualitativamente distinto para la estabilidad rápida** — la riqueza vino de
otro lado, ya identificado: $N\ge3$ (discreto, alcanzable con 3) permite que $b(p)$ deje
de ser monótona, y $V\neq C$ permite que $\mathrm{Cov}_w(V,C)$ cambie de signo. Ninguno
de los dos necesita $N$ infinito.

### Estatus (actualizado 2026-07-28: Coq hecho, aplicado al paper)

Riguroso, con la autocorrección documentada en línea. **✓ Coq**:
`coq/theories/PopoviciuVarianceBound.v`, sección `WeightedCauchySchwarz` — dos teoremas
nuevos, `wcov_is_variance_when_Y_eq_X` y `self_attention_covariance_nonneg`, reusando
`wvarZ_nonneg` (ya probado) sin maquinaria nueva; `./coq/check.sh`, exit 0, 0
`Admitted` (17 `Qed` en total en el archivo). Encontrado y corregido un bug real al
compilar: un comentario propio contenía literalmente `p*)` —la combinación de asterisco
y paréntesis de cierre termina un comentario de Coq antes de tiempo—, cerrando el bloque
de documentación a mitad de camino y produciendo "Syntax error: illegal begin of vernac."
en la línea siguiente; corregido reescribiendo esa frase sin la secuencia `*)`. El
corolario matricial ($d>1$, SDP) sigue sin intentar —mismo hueco de librería de álgebra
lineal ya catalogado para el resto de este archivo—.

**✓ Aplicado a `manuscript/paper.md`, §4.5.9** (junto a los otros dos punteros ya
agregados esta sesión): una frase notando que `FluctuationDissipation.v` ya da $Db(p)$
en general, y que $V=C$ (autoatención pura) generaliza el Caso A de Observación 9 a
cualquier $d,N$, ahora con su propio Coq.

## Siguiente paso

1. **Hecho.** Chequeo adversarial de la derivación completa (Caso A/B, condición de
   existencia, analogía con $\gamma$) — sobrevivió, con dos correcciones reales
   incorporadas arriba (caso degenerado $V_+=V_-=0$; precisión de categoría en la
   analogía con $\gamma$).
2. **Hecho — dos bugs reales encontrados (2026-07-26) y ambos corregidos (2026-07-27).**
   Coq del Caso B: `coq/theories/AttentionStabilityExactCriterionN2.v`, reusando `battn`/`dbattn` de
   `AttentionNonExpansive.v` (no redefinidos). El paper (Apéndice K.23, corregido
   2026-08-19, decía "G.17" — número obsoleto) cita este archivo
   como "0 admits"; al correr `./coq/check.sh` por primera vez esta sesión falló con
   `mytanh already exists` (import duplicado — corregido quitando el `Require Import`
   redundante de `HopfieldResidualInstability`, mismo patrón que
   `RelaxationGlobalContraction.v`). Tras ese fix apareció un segundo bug, real y distinto:
   (a) `nra` fallaba con "Cannot find witness" en `dbattn_neg_in_caseB` — producto triple
   (negativo × positivo × positivo) que `nra` no cierra en un solo paso; corregido
   partiéndolo en dos asserts intermedios, mismo patrón que el resto de la sesión. (b) Tras
   arreglar eso, un segundo error distinto (no de la clase `nra`): `case_B_stability_iff`
   estaba enunciado sobre la variable de sección fija `eta`, así que
   `exists_stabilizing_eta_range` fallaba al intentar aplicarlo a una `e` local distinta
   ("Unable to unify ... eta ... with ... e ...") — un bug estructural genuino, no de
   `nra`: las variables de sección no están universalmente cuantificadas dentro de la
   propia sección. Corregido re-enunciando `case_B_stability_iff` con un `e : R` explícito
   en vez de depender de `eta`. **El archivo compila limpio ahora** (`./check.sh`, exit 0,
   0 errores, confirmado en corridas independientes) — la cita "0 admits" de Apéndice K.23
   (corregido 2026-08-19, decía "G.17")
   es ahora verificable de nuevo.
3. **Hecho (2026-07-28).** La conjetura de $N\ge3$ (multiplicidad por alternancia de
   signo) se resolvió en dos partes: el lema de alternancia es, en realidad, un hecho
   elemental de análisis real (continuidad + cruce transversal, sin hipótesis de este
   problema) — ya no es conjetura; y se encontró una instancia explícita ($N=3$,
   $C=(-1,0,1)$, $V=(-1,10,-1)$) con exactamente dos ceros simples que alternan
   estabilidad, verificada numéricamente (no sólo simbólicamente). Cierra la pregunta de
   *existencia* del fenómeno de multiplicidad para $N\ge3$; no cierra genericidad (¿qué
   fracción de configuraciones la exhibe?), que queda como pregunta más fina, no
   perseguida.
4. **Hecho, parcialmente, con el alcance corregido (2026-07-28).**
   `coq/theories/AttentionFixedPointMultiplicityN3.v` — compila limpio, `./coq/check.sh`, exit 0, **0
   `Admitted`**, 18 `Qed`. Lo que se formalizó, distinto de lo que este ítem proponía
   originalmente: en vez de perseguir el lema de alternancia abstracto + existencia por
   TVI (riesgo real: ningún archivo de este proyecto usa `IVT_interv`/`continuity_pt`
   todavía, así que su disponibilidad en el subconjunto de paquetes jsCoq de este
   proyecto no estaba verificada — intentarlo hubiera sido una sesión de depuración
   abierta, no acotada), se encontró una ruta más limpia: en **cualquier** raíz $p_0$ de
   $\mathrm{Num}$ (es decir, cualquier punto fijo, sin importar su valor exacto
   transcendente), la regla del cociente se simplifica exactamente a
   $b'(p_0)=\mathrm{Num}'(p_0)/Z(p_0)$ (el término cruzado se anula porque
   $\mathrm{Num}(p_0)=0$) — y para esta instancia $\mathrm{Num}'(p)=\exp(-p)-\exp(p)$,
   de signo exactamente $-\operatorname{sgn}(p)$. Resultado: **todo punto fijo positivo
   es estable y todo punto fijo negativo es inestable, demostrado sin necesitar el valor
   exacto de $\operatorname{arccosh}(5)$ en ningún momento** —los teoremas
   `positive_root_is_stable` / `negative_root_is_unstable` toman la hipótesis
   `Num p0 = 0` genérica, no un valor numérico—. La **existencia** de esas raíces sigue
   sin Coq —descansa en la verificación numérica ya hecha (Python, $\sim10^{-17}$ de
   precisión)—, marcada como tal, no como probada; ver la nota de estatus del propio
   archivo `.v`. Registrado en `coq/_CoqProject`.
