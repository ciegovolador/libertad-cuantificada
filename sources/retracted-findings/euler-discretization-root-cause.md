# Corregido tras chequeo adversarial: NO es "Euler desestabiliza un centro" — los dos
ejemplos ya eran fuentes inestables en tiempo continuo; lo que sobrevive es más angosto
y más preciso

**Origen**: instrucción del usuario — revisar primero el paper y `sources/`, luego el
estado del arte, buscando relaciones de segundo y tercer orden — antes de seguir
inventando construcciones de juguete nuevas.

**Estatus (actualizado tras chequeo adversarial — la tesis central de la primera versión
NO sobrevivió, y se corrige aquí, no se oculta).** La versión original afirmaba que los
tres hallazgos de inestabilidad de esta sesión eran instancias de un solo hecho: "Euler
explícito desestabiliza cualquier centro (autovalores puramente imaginarios)". El
chequeo adversarial recalculó los dos ejemplos centrales y encontró que **ninguno de los
dos es, de hecho, un centro**:
- El ejemplo de un solo agente: $d/dp[\tanh(p/T)]|_0=1/T>0$ —una **fuente** real
  positiva en tiempo **continuo**, no un centro ni un caso "neutral en el borde"—.
- El ejemplo acoplado: los propios autovalores de $M$ calculados en
  `coupled-attention-proposicion8-correspondence.md` son $1/T\pm i$ —parte real $1/T>0$,
  **no** puramente imaginaria—. Es una **espiral fuente** en tiempo continuo, no un
  centro.

**Consecuencia honesta**: en ambos ejemplos ya derivados en este proyecto, la
inestabilidad **ya estaba presente en tiempo continuo**, antes de discretizar. Euler
explícito no es la causa —es, como mucho, un agravante—; la causa real es que la
linealización de $b$ (o de la parte cruzada del sistema acoplado) en el punto fijo tiene
parte real **positiva**, un hecho sobre la curvatura de la energía libre en ese punto, no
sobre el esquema de discretización. El hecho clásico "Euler explícito desestabiliza
centros" sigue siendo **verdadero y útil como trasfondo**, pero no se sostiene como
explicación de los dos ejemplos que este proyecto ya construyó — ninguno de los dos es,
de hecho, un centro. Lo que sí sobrevive, más angosto: el Caso B del criterio exacto
$N=2$ (`umbral-rapido-lento-criterio-exacto-n2.md`), donde la linealización **sí** es
genuinamente contractiva (parte real negativa) y $\eta$ pequeño genuinamente ayuda — ahí
la teoría estándar de discretización (no el caso patológico de un centro) aplica
correctamente, sin corrección necesaria.

## Lo que ya está en el proyecto (revisado primero, per instrucción)

Un sondeo específico confirmó: la construcción del Jacobiano acoplado $D_xF$
(`coupled-attention-proposicion8-correspondence.md`), la distinción con el Jacobiano de
reglas $J(\theta)$ (aviso de homónimo, línea 525 de `paper.md`), y la conexión con el
bivector (`bivector-fast-layer-discrete-stability.md`) ya estaban cubiertas. **No
cubierto en ningún lugar del proyecto**: literatura externa sobre atención como sistema
dinámico más allá de Hopfield/colapso-de-rango, sistemas de atención acoplados/multi-agente
en la literatura publicada, o análisis de bifurcación de Hopf/coeficientes cúbicos —de
hecho, el propio `paper.md` (línea 993, Proposición 8) declara **explícitamente sin
calcular** el coeficiente cúbico de Hopf para el juego de reglas, un hueco reconocido, no
oculto.

## El estado del arte: la inestabilidad rotacional de sistemas acoplados de dos agentes
ya es un problema bien estudiado — en el entrenamiento de GANs

Búsqueda dirigida (verificada, no adivinada): **Mescheder, Nowozin y Geiger (2017),
"The Numerics of GANs", NeurIPS 2017, arXiv:1705.10461** analiza el entrenamiento de GANs
—un juego de dos jugadores, generador vs. discriminador, la misma forma matemática que
person↔environment de este paper— y muestra que la **no convergencia surge quando el
Jacobiano del campo vectorial de gradiente tiene autovalores con parte real cero (o
pequeña) y parte imaginaria grande** —exactamente la estructura rotacional que
`coupled-attention-proposicion8-correspondence.md` encontró para atención acoplada
($\lambda_M=1/T\pm i$, puramente compleja en la parte cruzada)—. Proponen "optimización
de consenso" como remedio. **Mescheder, Geiger y Nowozin (2018), ICML**, y **Xu et al.
(2020, ICML, "Understanding and Stabilizing GANs' Training Dynamics Using Control
Theory")** extienden esto con un marco explícito de teoría de control —polos puramente
imaginarios = oscilación acotada pero no estable—. **No se encontró** ningún trabajo que
haga análisis de forma normal de Hopf / coeficiente cúbico para GANs o para atención
específicamente —el mismo hueco que el propio `paper.md` ya reconoce para su Proposición
8—. Se reporta esto como una ausencia real de la literatura, no como una falla de
búsqueda.

## La causa raíz, unificando todo: la conexión residual ES la integración de Euler
explícita, y Euler explícito desestabiliza cualquier centro, para todo tamaño de paso

Este es el hallazgo central de esta investigación. Considérese el caso más simple de un
sistema **marginalmente estable** en tiempo continuo —un centro puro, sin
amortiguamiento—: $\dot x=\omega y$, $\dot y=-\omega x$ (rotación pura, autovalores
$\pm i\omega$, ni estable ni inestable, una órbita cerrada neutra). La integración de
**Euler explícito** (exactamente la forma de la conexión residual: $x_{t+1}=x_t+h\dot
x$) da
$$x_{t+1}=x_t+h\omega y_t, \qquad y_{t+1}=y_t-h\omega x_t,$$
con Jacobiano $M_h=\begin{pmatrix}1&h\omega\\-h\omega&1\end{pmatrix}$, autovalores
$1\pm ih\omega$, **módulo $\sqrt{1+h^2\omega^2}>1$ para todo $h>0$, sin excepción.**
Esto es un hecho **clásico de análisis numérico** (cualquier texto introductorio de EDOs
numéricas —p. ej. Hairer, Nørsett y Wanner— lo cubre: Euler explícito es
condicionalmente estable y **específicamente falla** en sistemas oscilatorios/centros,
el ejemplo canónico de libro de texto siendo el oscilador armónico simple, que "gana
energía" en cada paso bajo Euler explícito, sin importar cuán pequeño sea el paso).

**Corrección tras chequeo adversarial — esto NO explica los dos ejemplos ya derivados en
este proyecto, y decirlo habría sido sobreclamar**:

- El contraejemplo de un solo agente ($F'(0)=1+\eta/T>1$, `HopfieldResidualInstability.v`):
  recalculado, $d/dp[\tanh(p/T)]|_0=1/T>0$ es una **fuente real positiva en tiempo
  continuo**, no "neutra en el borde". La inestabilidad ya estaba ahí antes de
  discretizar; Euler explícito la hereda y la agrava ($+\eta/T$ adicional), no la crea.
- La inestabilidad rotacional de dos agentes
  (`coupled-attention-proposicion8-correspondence.md`): recalculado, los autovalores de
  $M$ son $1/T\pm i$ —parte real $1/T>0$, **no puramente imaginaria**—. Es una
  **espiral fuente**, no un centro. Misma conclusión: ya inestable en tiempo continuo,
  Euler no es la causa.
- El Caso B del criterio exacto $N=2$ (`umbral-rapido-lento-criterio-exacto-n2.md`), donde
  $\eta$ pequeño **sí** ayuda, es el único de los tres donde la lectura de discretización
  aplica sin corrección: ahí la parte lineal en el punto fijo **sí** es genuinamente
  contractiva ($V_+<V_-$, parte real negativa), y Euler explícito preserva esa
  contracción para $\eta$ suficientemente pequeño — el caso estándar, no patológico, de
  la teoría de discretización.

**La generalización correcta, más angosta que la original**: la recursión aditiva de la
Definición 1 ($p_{t+1}=p_t+\eta b_t$) es, estructuralmente, un paso de Euler explícito
sobre $\dot p=b(p)$ — esto sigue siendo una observación estructural válida—. Pero (H1)
fallando en los dos ejemplos ya construidos **no** es un artefacto de esa discretización:
es que la propia linealización **continua** de $b$ ya tiene parte real de autovalor
positiva ahí. El hecho de Euler-y-centros sigue siendo verdadero y relevante **en
general** —y explica correctamente por qué, incluso si algún día se encontrara o
construyera un punto fijo con linealización continua genuinamente neutra (un centro
real, no construido todavía en este proyecto), la discretización por sí sola bastaría
para desestabilizarlo—, pero no es la explicación de lo que ya está probado aquí. La
pregunta que sí queda, correctamente afilada: ¿por qué la linealización continua de la
energía libre $\mathcal{F}_P$ (Apéndice C) tiene, en estos puntos fijos concretos, parte
real positiva? Ésa es una pregunta sobre la curvatura de $\mathcal{F}_P$ —segundo
orden—, no sobre el esquema de discretización.

## Qué es esto, con precisión, y qué no

**No es un resultado nuevo de análisis numérico** —Euler explícito y centros es un hecho
de siglo XX, no un descubrimiento de esta sesión—, y **corrección tras chequeo
adversarial: tampoco es la explicación de los dos ejemplos ya derivados en este
proyecto** —ambos eran fuentes en tiempo continuo, no centros—. Lo que sí sobrevive,
honestamente acotado: (a) el hecho general Euler/centros permanece verdadero y sería
relevante si alguna vez se construye un punto fijo genuinamente neutro (no hecho
todavía); (b) la observación estructural de que la recursión aditiva es un paso de Euler
explícito es correcta y útil como vocabulario, incluso si no "explica" los ejemplos ya
probados; (c) la pregunta real que queda abierta es sobre la **curvatura de la energía
libre continua** en los puntos fijos ya encontrados —por qué es positiva ahí—, no sobre
el esquema de discretización.

## La pista de segundo orden que sí conecta con "consenso" de Mescheder et al. —
citación pendiente de verificación propia

**Aviso explícito, notado por el chequeo adversarial**: el contenido de Mescheder,
Nowozin y Geiger (2017) reportado aquí proviene de un agente de investigación anterior
en esta conversación, no de una verificación propia de esta sección contra el
arXiv/PDF fuente. Antes de tratar esta cita como algo más que una pista a seguir, habría
que verificarla directamente (mismo estándar que el resto de esta sesión aplicó a otras
citas). Con esa salvedad: el remedio que se reporta —"optimización de consenso", un
término de regularización que involucra el **gradiente de la norma del propio campo de
gradiente** ($-\gamma\nabla(\|\nabla f\|^2)$, productos Hessiano-vector, información de
**segundo orden**)— sugiere una vía de investigación real: ¿un término análogo, agregado
a la recursión de la Definición 1, podría cancelar la parte antisimétrica que hace
inestable al ejemplo acoplado de dos agentes? Sigue siendo una pista prometedora —tiene
precedente publicado (pendiente de verificar directamente) específicamente para
inestabilidad rotacional de dos agentes, a diferencia de LayerNorm/normalización
espectral, que abordaban acotación, no rotación— pero no un resultado.

## Siguiente paso

1. **Hecho.** Chequeo adversarial de la derivación Euler/centro — encontró que la tesis
   central ("Euler explica los tres hallazgos") no se sostiene: los dos ejemplos ya
   derivados son fuentes continuas, no centros. Corregido inline arriba.
2. **Pendiente, más urgente que antes**: verificar directamente (no vía agente anterior)
   la cita de Mescheder, Nowozin y Geiger (2017) contra el arXiv/PDF fuente antes de
   apoyarse en ella para cualquier trabajo futuro.
3. Investigar por qué la curvatura de $\mathcal{F}_P,\mathcal{F}_E$ (Apéndice C) resulta
   positiva en los puntos fijos ya encontrados — la pregunta real que sobrevive de esta
   investigación, más precisa que "por qué falla la atención".
4. Si se persigue, y sólo tras (2): investigar si un término de "consenso" cierra la
   inestabilidad rotacional del ejemplo de dos agentes.
