# Auditoría conceptual: el paper contra sus propios conceptos (2026-09-05)

**Encargo**: «concepto y paper» — no conteos, no tests, no bookkeeping de Coq. Los conceptos
mismos, y si el texto los sostiene.

**Método**: leer la cadena conceptual completa —§1, Definición 1, Definición 2, la partición
$S/C$ de §2.1, la lectura AC de §2.3, la tabla percepción/acción de §4, la tabla de tres
lecturas del Apéndice C, la Observación 5— y contrastarla consigo misma. **No por grep de
nombres**: tres veces en esta sesión un grep por nombre dio falso positivo (`SlowFlowCannotLearn`
y `PredictionErrorMovesWv` están **ambos** en el paper, dichos en prosa propia sin esas
palabras). Todo lo de abajo se leyó en el texto vivo.

---

## C1 — $S = V\cdot N$ se llama «la subjetividad del agente» y no es del agente

Cuatro lugares independientes del propio paper dicen que $V$ es del **entorno**:

1. **Definición 1**: $V_i := W_v\,e_i$ — construido sobre las regiones del entorno $e_i$.
2. **El párrafo inmediatamente anterior a la Definición 2**: *«$V_i$ es esa región **ejercida**
   […] en el sentido de una capacidad invocada (afín a *tool-calling*: **la capacidad es del
   entorno, no del agente**)»*.
3. **Apéndice C**, columna de codificación predictiva: $N$ = *prior*/predicción (del agente),
   $C$ = hipótesis/datos sensoriales, **$V$ = consecuencia de cada hipótesis** — lado mundo.
4. **Observación 5**, demostrada y mecanizada: $\nabla_{W_v}\mathcal F = 0$; el flujo lento deja
   $W_v$ **intacto**. *«La sorpresa reescribe cómo el jugador consulta y gatea ($W_q,W_k$), no
   lo que devuelve ($W_v$).»* El agente no sólo no lo posee: **no puede aprenderlo**.

Y sin embargo, a pocas líneas de (2):

> **§2.1**: *«El numerador $S=V\cdot N$ es **la subjetividad del agente** —qué valora y
> necesita—; el denominador $C$ son las condiciones que el entorno le permite.»*

La etiqueta se propaga a por lo menos tres sitios más: §2.3 (*«la regla de cada jugador es **su
subjetividad** $S=V\cdot N$»*), la tabla de §4 (*«Percepción — cambiarse | **la subjetividad** |
numerador $S=V\cdot N$»*), y Apéndice K (*«la regla fija de Conway —$B3/S23$— es esa
subjetividad»*). El Apéndice A la fija en la tabla de símbolos: *«$S=V\cdot N$
(subjetividad)»*.

**Lo único del agente en $S$ es $N=W_qp$.** $S$ es un objeto **mixto**: necesidad del agente ×
virtud del entorno.

**No es fatal, es una etiqueta mal puesta, y tiene arreglo corto**: $S$ es *«el mundo tal como
este agente lo pondera»* —subjetividad en el sentido de **ponderación**, no de **propiedad**—.
Bajo esa lectura el eslogan se sostiene entero. Lo que no se sostiene es la lectura literal que
el texto induce hoy, y de ella cuelga C2.

---

## C2 — el reparto percepción↔numerador / acción↔denominador está invertido en su punto más limpio

La tabla de §4 reparte así:

| Ruta | Revisa | En $S/C$ | Libertad |
|---|---|---|---|
| **Percepción** — cambiarse | la subjetividad | numerador $S=V\cdot N$ | continuación |
| **Acción** — cambiar el mundo | las condiciones | denominador $C$ | de-meta |

Contrástese con la **Definición 2**, que fija qué es cada mitad:

$$S := \sum_i e^{\alpha_i/T}V_i, \qquad Z(C) := \sum_j e^{\alpha_j/T}, \qquad \alpha_i=\langle W_qp,\;W_ke_i\rangle.$$

De ahí, mecánicamente:

- $W_q$ y $W_k$ entran en $\alpha$, y $\alpha$ está en **las dos** mitades — en $S$ y en $Z$.
- **El único parámetro exclusivo del numerador es $W_v$.**

Y la **Observación 5** dice que $W_v$ es exactamente el que la percepción **no puede mover**,
mientras que $W_q$ y $W_k$ —los que sí mueve— están repartidos entre numerador y denominador.

> **O sea: lo único que vive sólo en el numerador es lo único que la percepción no toca; y todo
> lo que la percepción sí toca vive en las dos mitades a la vez.**

El reparto limpio «percepción revisa el numerador, acción revisa el denominador» **no sobrevive
a la Observación 5**, que es un resultado del propio paper. No es que la tabla sea inútil —el
contraste percepción/acción sigue siendo real y es el de la inferencia activa— pero su anclaje
en la partición $S/C$ es incorrecto tal como está escrito.

**Lo que sí es exacto**, y es más interesante que lo que la tabla dice: la percepción reescribe
el **enrutamiento** ($W_q,W_k$: a qué se atiende), y el **paso de valor** ($W_v$: qué se hace
con lo atendido) queda fuera de su alcance. Ése es el contraste que el paper ya tiene probado —
es la Observación 5bis, «dos canales estructuralmente independientes», enrutamiento vs. valor—
y es **otro** eje que el numerador/denominador. El paper tiene los dos ejes y los superpone.

---

## Qué NO es un hallazgo (verificado, contra mi propia sospecha inicial)

1. **`SlowFlowCannotLearnStability.v` está en el paper.** Buscar «flujo lento no aprende» da
   cero, pero el texto lo dice con sus palabras: *«…dependen de $W_q,W_k$, que el flujo lento sí
   reescribe […] de modo que **la invariancia es exacta para el criterio del canal de valor** y
   aproximada fuera de él»*.
2. **`PredictionErrorMovesWv.v` está en el paper**, con su conclusión cuantitativa completa:
   *«Aprender a predecir, por lo tanto, **sí** mueve la estabilidad, pero no la garantiza: el
   $W_v$ aprendido cumple el criterio del canal de valor si y sólo si
   $|1-\lambda'|+\eta\,|y|/|\bar e|<1$, es decir **sólo si el objetivo es chico frente a la
   escala del entorno que se lee**»*. La declaración abierta de la Observación 5 («mover $W_v$
   exige otro objetivo; queda declarado») **ya está contestada en el texto**.
3. **El eslogan $(V\cdot N)/C$ no esconde ningún movimiento.** La Definición 2 dice con todas
   las letras que es una convención notacional que renombra $b$, sin objetos nuevos. Honesto.
4. **El Apéndice C no comete C1**: su tabla pone $V$ del lado mundo, correctamente.

---

## Relación con el hallazgo P0 del informe anterior

C1 y C2 son del mismo tipo que el P0 de `reviews/dos-meses-sin-reflejar-2026-09-05.md` (el
planteo escalar confunde desplazamiento con costo): **los tres son etiquetas conceptuales que
el formalismo no sostiene**, y los tres se arreglan declarando, no re-demostrando. Ninguno toca
un teorema. Juntos son el mismo síntoma: la prosa interpretativa corre por delante de lo que la
Definición 1 asigna a cada lado.

---

## Plan

| | Acción | Alcance |
|---|---|---|
| **C1** | Reformular «$S$ es la subjetividad del agente» como «$S$ es el mundo ponderado por este agente»; ajustar los ecos de §2.3, §4, Apéndice A y Apéndice K | 4-5 frases, sin tocar matemática |
| **C2** | Reanclar la tabla de §4: el contraste real es **enrutamiento vs. paso de valor** (Observación 5 + 5bis), no numerador vs. denominador | reescribir la columna «En $S/C$» de la tabla |
| **P0** (informe anterior) | Declarar qué cuenta la coordenada escalar del entorno; declarar la norma en la Proposición 5 | **requiere decisión del autor** |

Nada aplicado. Los tres tocan `manuscript/paper.md` y esperan aprobación explícita.
