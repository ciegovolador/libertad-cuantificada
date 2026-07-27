# Hacia un criterio exacto, no sólo un ejemplo: (H1) para atención aditiva, $N=2$,
resuelto por completo — y una analogía estructural genuina con $\gamma$

**Origen**: el usuario, tras revisar que ningún hallazgo previo cierra ni refuta (H1) en
general, pide seguir afilando con el objetivo explícito de **cerrar la brecha o
refutarla del todo** — no quedarse en "un ejemplo la refuta". Este archivo generaliza el
contraejemplo de `hopfield-energy-bridge-h1-h4.md` (válido sólo para $V_\pm=\pm1$) a
**todo** par de valores $V_+,V_-$, obteniendo un criterio necesario y suficiente completo
para $N=2$ — no una refutación total, sino el análogo exacto de Corolario 1 (la tabla de
$\gamma$) para la capa rápida.

**Estatus (actualizado tras chequeo adversarial)**: la derivación central (Caso A/B, la
dicotomía completa) sobrevivió intacta. Dos correcciones reales incorporadas: (i) un
caso degenerado sin cubrir ($V_+=V_-=0$, donde $b\equiv0$ y todo $p$ es punto fijo, no
"ninguno"), y (ii) la analogía con $\gamma$ necesitaba una precisión más fuerte —no es
sólo "marcos distintos", es una diferencia de categoría (dos agentes vs. sistema
autónomo de una sola variable) que la sección correspondiente ahora nombra
explícitamente. Pendiente: Coq del Caso B (estabilidad), que no existía —sólo el Caso A
(repulsión) estaba formalizado en `HopfieldResidualInstability.v`.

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
$N=2$, (H1) —existencia y estabilidad local del punto fijo— se resuelve enteramente:
$$\text{(H1) se cumple} \iff |V_++V_-|<|V_+-V_-| \ \land\ V_+<V_- \ \land\ 0<\eta<\frac{2}{s}.$$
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

## Qué falta para $N\ge3$ (no resuelto aquí)

Para $N\ge3$ regiones (aún en 1D), $b(p)$ ya no es necesariamente monótona —el peso puede
desplazarse entre más de dos regiones de formas no monótonas—, así que puede haber
**múltiples** cruces de $b(p)=0$. Por el teorema del valor intermedio y la genericidad,
cruces consecutivos alternan signo de $db/dp$ —consistente con, y una posible
explicación estructural de, la cita de multiplicidad de Yun et al. (2020) ya usada en
`gaps-demostrados.md`—. Esto sugiere una conjetura natural: **para $N\ge3$, (H1) —que
exige un único punto fijo globalmente estable— falla genéricamente no por falta de
puntos fijos estables (puede haberlos, alternando con inestables) sino por falta de
UNICIDAD** —una hipótesis nueva, no derivada ni verificada en este archivo, candidata
para la próxima sesión—.

## Siguiente paso

1. **Hecho.** Chequeo adversarial de la derivación completa (Caso A/B, condición de
   existencia, analogía con $\gamma$) — sobrevivió, con dos correcciones reales
   incorporadas arriba (caso degenerado $V_+=V_-=0$; precisión de categoría en la
   analogía con $\gamma$).
2. **Hecho — dos bugs reales encontrados (2026-07-26) y ambos corregidos (2026-07-27).**
   Coq del Caso B: `coq/theories/H1ExactCriterionN2.v`, reusando `battn`/`dbattn` de
   `AttentionNonExpansive.v` (no redefinidos). El paper (Apéndice G.17) cita este archivo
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
   0 errores, confirmado en corridas independientes) — la cita "0 admits" de Apéndice G.17
   es ahora verificable de nuevo.
3. **Pendiente, no hecho.** La conjetura de $N\ge3$ (multiplicidad por alternancia de
   signo) — sigue siendo el paso más valioso pendiente, y el más cercano a "cerrar la
   pregunta general" en vez de sólo el caso $N=2$. No perseguido en esta sesión.
