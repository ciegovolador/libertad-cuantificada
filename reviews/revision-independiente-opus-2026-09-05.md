# Revisión independiente (Opus, dos agentes fríos) — última semana (2026-09-05)

**Encargo**: investigación independiente con Opus; revisar sesiones y archivos nuevos de al
menos la última semana; buscar conceptos **portantes** no aplicados al paper.

**Montaje**: dos agentes Opus **arrancados en frío** (no forks — un fork habría heredado los
puntos ciegos de esta sesión). Ámbitos partidos para que no colisionaran: uno sobre el **log de
sesiones** (`TODOS.md` 2026-08-29→09-05 + `NUCLEO.md`), otro sobre los **archivos nuevos**
(`sources/*.md` y `coq/theories/*.v` de esa ventana). A los dos se les impuso: verificar contra
la **prosa viva** del paper en ≥3 formulaciones antes de reportar, y no repetir los once
hallazgos ya conocidos.

**Higiene**: entre los dos descartaron **18** candidatos iniciales al verificarlos. Los dos
reprodujeron en frío los falsos positivos que esta sesión ya había corregido (flujo lento,
error de predicción, recta de consenso, criterio del canal de valor, Observación 5ter). Eso
sube la confianza en lo que **sí** reportaron.

**Todo lo de abajo lo verifiqué yo contra el archivo, no lo relaté.**

---

## P0 — REGRESIÓN VERIFICADA: la Observación 7 redefine (H1) como su mitad local, y afirma un «si y sólo si»

Es el hallazgo más grave de toda la jornada, y es una **corrección registrada que nunca
aterrizó**.

**(H1), como el propio paper la define** (línea 3621):

> **(H1)** Estabilidad global de la capa rápida ($x^*(\theta)$ único, **globalmente
> asintóticamente estable**, $\rho(D_xF)<1$)

**La Observación 7, texto vivo** (línea 3689):

> **Observación 7 (criterio exacto de (H1) para $R=2$, más fuerte que "abierta").** […] (H1)
> —existencia y estabilidad **local** del punto fijo— se resuelve **por completo**: se cumple
> **si y sólo si** $|V_++V_-|<|V_+-V_-|$ (existencia), $V_+<V_-$ […] y $\eta$ menor que un
> umbral explícito.

Redefine (H1) como su mitad local y sobre esa redefinición monta un **bicondicional**. El paper
se contradice a sí mismo en otros dos sitios, que es la prueba más limpia de que el error está
en la Observación 7 y no en ellos:

- **línea 3621, la misma fila**: Observación 7 es *«no una resolución completa de
  existencia/unicidad/estabilidad global, sólo lo mínimo para falsear (H1)»*;
- **línea 3736, Observación 9**: lleva el matiz correcto — *«sin resolver existencia ni
  estabilidad global, las dos piezas de (H1) que siguen abiertas para $R$ general»*.

**Y el log dice que ya se arregló.** `TODOS.md:2445-2449`, literal:

> «Observación 7 además se corrigió por separado: su propio enunciado abreviaba (H1) a
> "existencia y estabilidad local", perdiendo la cláusula de estabilidad **global** que (H1)
> exige — **arreglado**, y se le dio crédito explícito a la mitad $V_+<V_-$…»

**Verificado en git por mí**: `git log -S "existencia y estabilidad local del punto fijo" --
manuscript/paper.md` devuelve **un solo commit — el que la introdujo** (`7c5e635`); nunca se
tocó. Y `git log -S "existencia, unicidad y estabilidad global"` no devuelve nada. La **mitad**
del arreglo descrito sí aterrizó (el crédito a la rama $V_+<V_-$ está en el texto actual); la
mitad que importa, no.

**Por qué es portante**: (H1) es lo que consume el Hecho 5 y por lo tanto lo que sostiene al
Teorema 1; K.3 y K.13 se presentan como «rutas que cierran (H1) de un jugador». Un
«(H1) vale si y sólo si…» que redefine (H1) como su mitad local es exactamente el modo de falla
para el que se escribió el STYLE_GUIDE §XVII, y está en el único resultado que el paper anuncia
como *«más fuerte que abierta»*.

**Ruta de arreglo, en el orden que manda `CLAUDE.md`**: intentar primero el **cierre real**, no
el matiz. Sobre la rama $V_+<V_-$ la conducta $b$ es escalar, estrictamente monótona y acotada,
así que la atracción **global** es un argumento corto y plausible (y la maquinaria tanh —
`TanhBoundGlobalContraction.v`, `UniformDecreaseRate.v`— ya está construida). Sólo si eso
falla, requalificar la cláusula.

---

## P1 — el acoplamiento de dos jugadores **es** la off-diagonal del transporte

`sources/separabilidad-derivada-2026-09-04.md` + `coq/theories/SeparabilityFromCubeKeys.v`
(6 resultados, 0 `Admitted`).

Sobre claves de cubo la medida producto fuerza
$b_1=\frac{m_1}{s}\tanh a_1+\frac{m_2}{s}\tanh a_2$: la forma separable **no se supone, se
deriva**. La ganancia cruzada es $m_2/s$, la entrada **fuera de la diagonal** de $M$.

> **A transporte diagonal no hay juego.**

**Lo que eso le hace al paper**: *todas* las clausuras de piezas de (H1) que el proyecto tiene
sobre esta familia —`TanhBoundGlobalContraction`, `FixedPointUniquenessOrbit`,
`UniformDecreaseRate`, `TransportSignDichotomy`— viven en $m_2=0$, **exactamente donde el
problema acoplado no está acoplado**. El paper llama a esas clausuras «(H1) de un jugador»
repetidamente (líneas 75, 2818-2822, 3490 ss.) pero **nunca dice por qué**: que el carácter de
un jugador está *forzado* por el transporte diagonal, y que la fuerza del acoplamiento es
exactamente $|m_2|/s$.

Cierra además el último supuesto blando declarado de toda la línea del mapa acoplado
(`CoupledSmallGain.v` declaraba la separabilidad *«una elección de modelo declarada, no
derivada»*).

**Alcance a arrastrar**: $n=2$ coordenadas, transporte **lineal** (uno no lineal no da suma de
tanh), la cota cruzada no está probada alcanzada, y no componer la partición $n=2$ con el
reparto $1/R$ de regiones — *«dos instancias del mismo modelo, no una composición»*.

---

## P1 — el eslogan $(V\cdot N)/C$ **no** determina el corte $V$/$N$; sólo fija la ranura $C$

De la auditoría de las seis biyecciones (Hallazgo 3, deliberadamente no aplicado por *caveat
sprawl*). La notación fija sólo $C\to$ Key, porque «$/C$» **significa** $/Z(C)$. El mapeo M6
(Q←$V$, K←$C$, Val←$N$) preserva $/Z(C)$ literalmente y sigue tipando como $V\cdot N$,
significando la agregación **opuesta**. Lo que ancla $N\to$Query es la **aridad**; lo que ancla
$V\to$Value es la **Proposición 1**. Ninguno de los dos es el eslogan.

La única defensa que el paper da de la partición (líneas 248-253) es que *«la partición ingenua
$(V\cdot Q)/K$ es dimensionalmente incoherente; las condiciones $C$ intervienen dos veces… en
el denominador $Z(C)$»* — que es exactamente el punto: **protege $C$ y no dice nada sobre $V$
vs $N$**. Y el párrafo siguiente da el corte por zanjado: *«La identidad tiene dos partes, y esa
partición $S/C$ se repite en todo el trabajo.»*

**Distinto del hallazgo C1 ya conocido** (llamar «subjetividad del agente» a $S$): aquél es
sobre la **propiedad** de $V$; éste es sobre si la notación fija **cuál de $V,N$ se agrega**.
Es una frase, y el párrafo ya aplicado del Hallazgo 2 da la plantilla.

---

## P1 — «todo el cambio de $S$ es selección pura» se presenta como consecuencia de la Observación 5, y presupone la asignación de ranuras

La Observación 5 prueba $\nabla_{W_v}\mathcal F=0$ porque $Z$ no contiene $W_v$ — un hecho sobre
**cualquier matriz que ocupe la ranura de valor**. §2.1 (265-271) y H.8 (1669-1672) lo leen como
«el repertorio de virtudes es fijo» y concluyen *«todo el cambio de $S$ es **selección pura**»*,
lo que además exige que las virtudes sean lo que ocupa esa ranura.

No es circular —la Proposición 1 da apoyo independiente— así que es un **arreglo de atribución
de una frase**, no una retractación: consecuencia de una decisión de nombres **más** la
Proposición 1, no de la Observación 5 sola. Pero «el juego lento sólo puede re-seleccionar sobre
un repertorio fijo, nunca transmitir» es un titular sobre el juego de reglas y sobre la
descomposición de Price, enunciado hoy como teorema de dos escalas.

---

## P2 — §6.4 declara «mismo estatus» y pone marcas distintas

Línea 1292: Observaciones 11 y 11bis van **⊢** *«con tres hechos estándar importados como
hipótesis explícitas, **mismo estatus que $P\succ0$ en la fila del Teorema 1**»*.
Línea 1310: el Teorema 1 va **◐**, y uno de sus dos eslabones abiertos **es** ese $P\succ0$
importado.

Si el estatus es el mismo, la marca tiene que ser la misma. §6.4 se declara partición con
criterio uniforme, así que es autocontradictorio tal como está. Registrado en
`TODOS.md:2965` como *«no accionado»*.

---

## Corregido de un agente: el cono simétrico negativo está restringido a los vértices

El agente de archivos lo reportó como hallazgo 1, con $\mathrm{Cov}_w(V,C)=\frac{1-\rho^2}{n}M$
*«uniformemente en la consulta $i^\star$»*, y de ahí «rotación nula $\iff M$ simétrica»,
«criterio de Observación 9 $\iff M$ definida negativa», y la rama saciada como **un rayo** de un
cono de dimensión $n(n+1)/2$.

**El propio proyecto corrigió ese alcance una hora después de escribirlo**
(`medida-producto-claves-cubo-2026-09-03.md` §4): $i^\star$ recorre **vértices** del cubo, donde
todos los $|N_l|$ coinciden y la diagonal es escalar. Para consulta arbitraria la covarianza
sigue diagonal pero **ya no escalar**, y la equivalencia «$M$ simétrica $\iff$ sin rotación»
**deja de valer** — medido, $\max|A|\approx3\times10^{-2}$ en consultas aleatorias contra
$10^{-17}$ en vértices. Y no es tecnicismo: la capa rápida itera $p_{t+1}=p_t+\eta b(p_t)$ y
**$p$ no vive en los vértices**.

Así que el cono da el criterio local **en los vértices**, no a lo largo de la trayectoria. El
agente señaló otras salvedades (no mecanizado; tensión con la Observación 10) pero no ésta, que
es la decisiva. **No integrar sin ella.**

---

## La mitad constructiva de la decisión abierta (P0 del informe anterior)

`sources/que-cuenta-la-coordenada-del-entorno-2026-09-04.md` no sólo diagnostica la conflación
desplazamiento/costo: **propone la resolución**. Parametriza la ganancia cruzada como
$\propto R^{-\alpha}$, y $\alpha$ se lee como **cuán organizado está el entorno** — Coleman 1982
$\to\alpha=0$, Penrose 1946 $\to 1/2$, Olson 1965 $\to 1$. Y observa que el $\mu'/\lambda'$ del
propio núcleo (la cultura como lo que instala coherencia) es exactamente el mecanismo que
**baja** $\alpha$.

Eso cambia la naturaleza de la decisión pendiente: de «convención arbitraria del autor» a
**propiedad empírica con escala y con literatura**. No la elimina; cambia qué se está
decidiendo.

---

## Confirmado por los dos agentes, en frío: 18 candidatos disueltos

Entre ambos verificaron y descartaron 18 candidatos por estar **ya en el paper, en su propia
prosa** — incluidos los cinco que esta sesión ya había corregido. Vale como calibración: el
paper está mucho más al día de lo que cualquier grep por nombre sugiere, y el modo de falla
dominante no es «falta contenido» sino **«la prosa interpretativa dice algo más fuerte que lo
que el formalismo asigna»** — que es exactamente P0, C1, C2 y los dos P1 de arriba.

---

## Plan, por riesgo

| | Acción | Depende de |
|---|---|---|
| **P0** | Observación 7: **intentar el cierre global real** sobre la rama $V_+<V_-$ ($b$ escalar, monótona, acotada; maquinaria tanh ya construida). Si no cierra, restaurar la cláusula global | nada — el hueco es incondicional |
| **P1a** | Decir por qué las clausuras de (H1) son «de un jugador»: transporte diagonal ⟹ $m_2=0$ ⟹ no hay juego | nada |
| **P1b** | Una frase: el eslogan fija la ranura $C$, no el corte $V$/$N$ | nada |
| **P1c** | Reatribuir «selección pura» a Observación 5 **+** Proposición 1 | nada |
| **P2** | Alinear las marcas ⊢/◐ de Observación 11 y Teorema 1 | nada |
| — | Cono simétrico negativo | **no integrar** sin la restricción a vértices |
| — | Eje de magnitud (contención, techos, $1/w_j$, $2^n$) | la decisión de norma |

Nada aplicado. Todo toca `manuscript/paper.md` y espera aprobación explícita.
