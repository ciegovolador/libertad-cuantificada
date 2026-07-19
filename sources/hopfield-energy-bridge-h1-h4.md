# Ditching la ingeniería de Transformers para (H1)/(H4): la energía de Hopfield ya
resuelve esto — pero para una recursión distinta a la que el paper usa

**Origen**: usuario pide, explícitamente, dejar de parchar (H1)–(H4) con trucos de
arquitectura de Transformers (LayerNorm, normalización espectral — la vía de
`sources/retracted-findings/h4-boundedness-lambda-prime.md`, que un chequeo adversarial ya mostró
insuficiente) y en vez de eso volver a las dos libertades mismas, pensar como matemático,
buscar en fuentes propias e investigación independiente, considerar efectos de segundo y
tercer orden.

**Estatus (actualizado tras chequeo adversarial, 2026-07-18)**: hallazgo estructural
verificado contra la literatura citada por el propio paper (Apéndice C) y contra un
teorema publicado (verificado independientemente término a término contra el PDF
fuente). El chequeo adversarial **confirmó y fortaleció** el resultado central —al punto
de producir un **contraejemplo explícito de inestabilidad para el propio ejemplo
trabajado del paper** (ver más abajo, sección "Por qué esto NO se aplica")— y corrigió
tres errores reales (un error de dimensión en el Hessiano, un uso indebido del Lema A1 de
Ramsauer como cota "gratis", y la afirmación original de "no-genericidad" de $b=0$, falsa
para el propio ejemplo del paper). Todavía **no** verificado en Coq. Sigue el proceso:
creativo → riguroso → **adversarial (hecho)** → Coq (pendiente) → aplicación (no
propuesta aún).

## El punto de partida: Apéndice C ya prueba que la conducta $b$ es exactamente la
actualización de las redes de Hopfield modernas

`manuscript/paper.md`, Apéndice C, ya establece —no como analogía, como identidad exacta,
Coq-verificada para $N=2$ y citada para $N$ general— que la conducta
$b=\sum_iw_iV_i$ de la Definición 1 es **literalmente** el denoiser exacto de Tweedie de
un proceso de difusión, y que esta fórmula **coincide, término a término, con la regla de
actualización de las redes de Hopfield modernas** (Ramsauer et al., 2020, "Hopfield
Networks is All You Need", arXiv:2008.02217):
$$\xi^{new} = X\,\operatorname{softmax}(\beta X^\top \xi).$$
Esto no es una lectura nueva de este archivo — ya está en el paper, citado, Coq-verificado
para el caso exacto. Lo que este archivo agrega es preguntar: **¿el teorema de
convergencia global que Ramsauer et al. ya demostraron para esa actualización se aplica
también a (H1)–(H4) del paper?**

## El teorema de Ramsauer et al. (verificado independientemente contra el PDF fuente,
arXiv:2008.02217v3, ICLR 2021)

Definen la energía
$$E(\xi) = -\operatorname{lse}(\beta, X^\top\xi) + \tfrac12\xi^\top\xi + \beta^{-1}\log N + \tfrac12 M^2, \qquad M:=\max_i\|x_i\|,$$
con $\operatorname{lse}(\beta,x):=\beta^{-1}\log\sum_i\exp(\beta x_i)$ el log-sum-exp.
Prueban, **sin ninguna hipótesis de acotación como condición previa** (la acotación sale
como consecuencia, Lema A1: $0\le E\le 2M^2$):

- **Teorema 1**: la actualización $\xi_{t+1}=X\,\operatorname{softmax}(\beta X^\top\xi_t)$
  hace que $E(\xi_t)\to E(\xi^*)$ para algún punto fijo $\xi^*$ —convergencia global de
  la energía, para **todo** punto inicial $\xi_0\in\mathbb{R}^d$, sin restricción de
  compacidad como hipótesis—. Prueba vía el Concave-Convex Procedure (CCCP; Yuille y
  Rangarajan, 2002) sobre la descomposición $E=\underbrace{\tfrac12\xi^\top\xi}_{\text{convexo}} + \underbrace{(-\operatorname{lse})}_{\text{cóncavo}}$, que a su vez descansa en el
  **teorema de convergencia global de Zangwill** (vía Sriperumbudur y Lanckriet, 2009).
- **Teorema 2**: fortalece esto — $\xi_{t+1}-\xi_t\to0$ y, si el conjunto de nivel
  $L(E^*)$ es finito, $\xi_t$ converge a un punto estacionario (no sólo la energía).
- **Lema A1**: $0\le E(\xi)\le 2M^2$ **— corrección tras chequeo adversarial**: esta cota
  NO es un hecho estático libre, válido para cualquier $\xi\in\mathbb{R}^d$. Para
  $\xi=tv$ con $\|v\|=1$ fijo y $t\to\infty$, $E(tv)\approx\tfrac12t^2 - tM + c\to\infty$
  — la cota $\le2M^2$ sólo se sostiene porque los iterados de Ramsauer
  ($\xi_t=b(\xi_{t-1})$, $t\ge1$) están automáticamente confinados al casco convexo de
  los patrones ($\|\xi_t\|\le M$) **por la forma de reemplazo de la iteración misma**, no
  por una propiedad de $E$ independiente de qué iteración se usa. Consecuencia
  importante, verificada abajo: **esto mata la esperanza de reusar $E$ como función de
  Lyapunov bajo la recursión residual del paper** — no es una pregunta abierta, es un
  "no" verificable.

Esto es, punto por punto, lo que (H1) y (H4) piden —existencia+unicidad+estabilidad
global del equilibrio, y acotación casi segura de los iterados— **ya demostrado, en 2020,
para exactamente la función $b$ que la Definición 1 usa**, con una prueba que desciende de
**teoría clásica de sistemas dinámicos (Zangwill, 1969) y de redes de Hopfield clásicas
(Hopfield, 1982/1984)** — no de ningún truco específico de Transformers. Es, literalmente,
la petición del usuario: la matemática que cierra esto es más vieja que los Transformers,
y no depende de softmax como "arquitectura de red neuronal" sino de softmax como
**distribución de Gibbs con energía convexificada por un ancla cuadrática** — un objeto de
física estadística/optimización, no de ingeniería.

## Por qué esto NO se aplica directamente al paper — y por qué es interesante que no

Aquí está el hallazgo real, no sólo la cita. La actualización de Ramsauer et al. es un
**reemplazo**:
$$\xi_{t+1} = b(\xi_t) \qquad \text{(Hopfield)}.$$
La Definición 1 del paper usa una **recursión residual**:
$$p_{t+1} = p_t + \eta\, b(p_t, E_t) \qquad \text{(paper, línea 145).}$$

Estas son dos sistemas dinámicos **genuinamente distintos**, no dos formas de escribir lo
mismo, y la diferencia se ve exactamente en dónde importa: el punto fijo.

- **Punto fijo de Hopfield**: $\xi^*=b(\xi^*)$ — el estado es **consistente consigo
  mismo** bajo la atención (una condición de punto fijo genuina, típicamente satisfecha
  cerca de cualquier patrón almacenado bien separado).
- **Punto fijo del paper**: de $F(p^*;\theta)=p^*$ con $F(p;\theta):=p+\eta b(p;\theta)$
  y $\eta>0$, se obtiene $p^*+\eta b(p^*)=p^*\iff b(p^*)=0$ — el estado es punto fijo
  **si y sólo si la conducta se anula exactamente**.

Estas no son la misma condición, y un chequeo adversarial independiente (2026-07-18)
confirmó el punto y lo hizo **más agudo y más grave** de lo que esta sección planteaba
originalmente — la versión de abajo reemplaza el argumento de "no-genericidad", que el
chequeo mostró **falso para el propio ejemplo del paper**, por un contraejemplo explícito.

**La razón estructural, más nítida que "las condiciones de punto fijo difieren".**
Por diferenciación directa de la energía de Hopfield, $\nabla E(\xi)=\xi-b(\xi)$ — es
decir, $b(\xi)=\xi-\nabla E(\xi)$. Sustituyendo en la recursión del paper:
$$p_{t+1}=p_t+\eta\,b(p_t)=p_t+\eta\big(p_t-\nabla E(p_t)\big)$$
—y como $E(\xi)=-\operatorname{lse}(\beta,X^\top\xi)+\tfrac12\xi^\top\xi+\text{const}$, el
término $\tfrac12\xi^\top\xi$ de $\nabla E$ es $\xi$ mismo, así que el $p_t$ extra de la
recursión del paper **cancela exactamente el ancla cuadrática** de $\nabla E$, dejando
$$p_{t+1}=p_t+\eta\,\nabla\!\operatorname{lse}(\beta,X^\top p_t)$$
— **ascenso de gradiente, no descenso**, sobre el término log-sum-exp **sin** el ancla
cuadrática que lo hacía acotado. Ramsauer et al. prueban convergencia para descenso
amortiguado sobre la energía completa (con ancla); la recursión del paper es ascenso sobre
la mitad no acotada de esa misma energía. No es una diferencia técnica menor —es la razón
precisa, verificable por álgebra directa, de por qué la recursión del paper no hereda
ninguna garantía de Ramsauer et al., y por qué debería *esperarse* inestabilidad, no sólo
"no está probada la estabilidad".

**Contraejemplo explícito, en el propio ejemplo del paper (Apéndice C, denoiser de
difusión).** La sección original de este archivo afirmaba que $b=0$ es "no genérico" para
valores $V_i$ no centrados en el origen —pero el ejemplo que el propio paper trabaja tiene
$V_+=+1,V_-=-1$: **centrados exactamente en el origen**. Ahí, $b(p)=\tanh(p/T)$ y
$b(0)=0$: el punto fijo **sí existe** ($p^*=0$). La pregunta entonces no es existencia,
es estabilidad —y ahí es donde el contraejemplo pega: $F(p)=p+\eta\,\tanh(p/T)$,
$F'(p)=1+\dfrac{\eta}{T}\,\mathrm{sech}^2(p/T)$, así que
$$F'(0) = 1+\frac{\eta}{T} > 1 \quad\text{siempre (}\eta,T>0\text{)}.$$
**$p^*=0$ es un punto fijo repulsor, no atractor, para todo $\eta,T>0$.** Esto no es "(H1)
no probada" para el ejemplo trabajado del propio paper — es **(H1) falsa, con
demostración de una línea**, para la única instancia que el paper resuelve en forma
cerrada. El error de la versión original de esta sección era buscar la brecha en la
*existencia* (planteando "genéricamente $b\neq0$"); la brecha real, más grave, está en la
*estabilidad*, y aparece incluso en el caso más simple y más centrado que el paper tiene.

**Esto explica, con precisión matemática y con un contraejemplo verificado —no sólo "no
se ha probado"— por qué (H1) es genuinamente difícil para la instancia del paper**: la
recursión residual, motivada por imitar la "conexión residual" de Vaswani (línea 147 lo
dice explícitamente), es —por la cancelación algebraica de arriba— ascenso de gradiente
sobre la parte no anclada de una energía cuya versión completa Ramsauer et al. sí saben
hacer descender globalmente. El paper heredó la función $b$ de Hopfield/atención, pero al
envolverla en "+$p_t$" en vez de dejarla reemplazar a $p_t$, invirtió el signo del término
que hacía que esa función tuviera un punto fijo atractor.

## La consecuencia constructiva: cerrar (H1)/(H4) exige elegir, explícitamente, qué tipo
de capa rápida se está modelando — y ambas opciones son reales, no una parche y una pura

**Opción A (lo que el paper ya hace): recursión residual.** Motivada por la arquitectura
real de Transformers (conexión residual, Vaswani 2017) y por la lectura de codificación
predictiva del Apéndice C ("relajación al equilibrio" — un paso *pequeño* hacia un
objetivo, no un salto completo). Es la elección más fiel a "cómo entrena realmente un
Transformer". Pero su condición de punto fijo ($b=0$) no tiene, hasta donde la literatura
citada en el propio paper llega, un teorema de existencia+unicidad+estabilidad global
análogo al de Hopfield.

**Opción B (lo que Ramsauer et al. ya resuelven): recursión de reemplazo.** Motivada por
la memoria asociativa clásica (Hopfield, 1982) y su versión moderna continua (Ramsauer et
al., 2020) — $p_{t+1}=b(p_t,E_t)$, sin el "+$p_t$". Esta es también una lectura real y
publicada del mismo cómputo de atención —no inventada para este argumento—, con Teorema
1/2/Lema A1 de Ramsauer et al. dando (H1) y (H4) **como teoremas, genuinamente globales,
sin condición de acotación previa**, derivados de teoría de sistemas dinámicos clásica
(Zangwill 1969) sobre una energía con un ancla cuadrática **intrínseca** al modelo (el
término $\tfrac12\xi^\top\xi$ de la propia definición de Hopfield, no una normalización
añadida por fuera como LayerNorm).

**El precio honesto de la Opción B**: se pierde la lectura de "relajación", "paso
pequeño", "conexión residual" que conecta el Apéndice C con la codificación predictiva de
Friston y con la arquitectura real de Transformers entrenados con descenso de gradiente
—Hopfield es explícitamente un modelo de **recuperación de memoria** (unas pocas
iteraciones hasta convergencia a un patrón almacenado), no de aprendizaje continuo paso a
paso—. Cambiar la Definición 1 a la Opción B cambiaría qué fenómeno se está modelando, no
sólo qué hipótesis técnica se satisface.

## Segundo y tercer orden, como pide el usuario: qué hace que la energía de Hopfield
funcione, matemáticamente, y por qué eso es genuinamente distinto de LayerNorm

El chequeo adversarial de `retracted-findings/h4-boundedness-lambda-prime.md` encontró que LayerNorm no
tiene una razón matemática intrínseca para ser una contracción —su Jacobiano no se mostró
no-expansivo, y de hecho puede tener norma arbitrariamente grande cerca de
$\mathrm{var}\approx0$. La energía de Hopfield evita esto **por construcción de segundo
orden**: su Hessiano es —**corrección tras chequeo adversarial**: la forma original de
esta sección tenía un error de dimensión ($X^\top X$ es $N\times N$, no conforma con
$I$, que es $d\times d$; la forma correcta lleva $X$, no $X^\top X$, fuera del paréntesis—
$$\nabla^2E(\xi) = I - \beta\, X\big(\mathrm{diag}(w)-ww^\top\big)X^\top,$$
$d\times d$, consistente. El término $I$ viene del ancla cuadrática $\tfrac12\xi^\top\xi$;
el segundo término usa el mismo Jacobiano del softmax que el Apéndice C del paper ya
identifica como la covarianza de fluctuación-disipación $\mathrm{Cov}_w(V,C)$ (verificada
en Coq, `FluctuationDissipation.v`) — la identificación estructural sobrevive la
corrección, **sólo en el caso autoasociativo** $V=C=X$ (mismos vectores como claves y
valores), que es una restricción real, no automática en la Definición 1 del paper (donde
$V_i=W_ve_i$ y $C_i=W_ke_i$ son, en general, proyecciones distintas del mismo $e_i$; sólo
coinciden si $W_v=W_k$, un caso especial no asumido en general). El "por qué funciona" de
Hopfield **no es un truco externo**: es que el ancla cuadrática domina la curvatura
negativa que el softmax puede introducir, para $\beta$ (temperatura inversa)
suficientemente pequeña frente a la escala de $X$ — la misma intuición de "$T$ grande
ayuda" que apareció en el intento de LayerNorm, pero aquí **derivada del Hessiano real de
una energía real**, no supuesta por analogía. Es, en sentido estricto, un argumento de
**segundo orden** (convexidad vía Hessiano) sobre el objeto que las dos libertades ya
usan (el Jacobiano del softmax, ya presente en el Apéndice C) — no una importación nueva,
pero condicionado a $W_v=W_k$, una hipótesis adicional real, no gratuita.

**Nota importante, dado el hallazgo de arriba**: esta sección analiza la curvatura de la
energía de Ramsauer —la Opción B (reemplazo)—, no la recursión residual del paper (Opción
A). Con la cancelación algebraica mostrada arriba (la recursión del paper es ascenso sobre
la mitad no anclada de $E$), este Hessiano no gobierna la estabilidad de la Opción A en
absoluto: su Hessiano relevante sería el de $-\operatorname{lse}$ sola (sin el $+I$ del
ancla), que **no** tiene la contribución convexificante que hace funcionar a Hopfield —
consistente con el contraejemplo explícito de $F'(0)>1$ de la sección anterior.

## Qué NO toca esto: el resto del paper que depende de la recursión residual

Antes de proponer nada, se verificó que el resto del aparato del paper que usa
$p_{t+1}=p_t+\eta b_t$ no se rompe si esta pregunta queda abierta (es decir, esto no es
urgente de resolver para que el resto sostenga):
- La identidad del denoiser de difusión (Apéndice C) es sobre el valor **estático** de
  $b$ en un instante, no sobre la dinámica iterada de $p$ — no depende de qué recursión
  envuelve a $b$.
- La identidad de Price (Observación 1bis) es explícitamente "a un instante fijo" — misma
  razón, no depende de la recursión.
- Proposición 3/4/8 (el caso LQ, la Reina Roja de reglas) usan un **mapa afín** genérico
  $F$, no específicamente la forma residual con atención — no se ven afectadas.
- El único lugar que sí depende exactamente de la forma residual es (H1)–(H4) mismas
  (Definición 7, línea 535, $x_{t+1}=F(x;\theta)$, con $F$ instanciado como la recursión
  residual) — que es, precisamente, lo que este archivo investiga.

## Chequeo adversarial (2026-07-18, agente independiente) — resumen y estatus por pieza

Corrido antes de cualquier aplicación a `paper.md`, mismo protocolo que en
`retracted-findings/h4-boundedness-lambda-prime.md`. Resultado, pieza por pieza:

- **Argumento central (puntos fijos distintos)**: **confirmado, y fortalecido** — la
  descomposición $b(\xi)=\xi-\nabla E(\xi)$ da una razón algebraica exacta (cancelación
  del ancla cuadrática), no sólo una observación sobre condiciones de punto fijo.
- **"$b=0$ no genérico"**: **falso como se afirmaba** — el propio ejemplo del paper
  (Apéndice C, $V_\pm=\pm1$) tiene $b(0)=0$. Reemplazado arriba por un contraejemplo de
  inestabilidad explícito y más fuerte ($F'(0)=1+\eta/T>1$ siempre).
- **Lema A1 como cota reusable**: **investigado y descartado** — no es un hecho estático
  de $E$, depende de la forma de reemplazo. Corregido arriba.
- **Fórmula del Hessiano**: **error de dimensión real**, corregido arriba; la
  identificación con $\mathrm{Cov}_w(V,C)$ sobrevive sólo bajo $W_v=W_k$ (caso
  autoasociativo), no en general.
- **Propuesta Krasnoselskii-Mann**: sin gap fatal, pero **incompleta como estaba
  planteada** — no establece que $b$ sea no-expansiva/promediada, que es exactamente el
  tipo de propiedad que este archivo no logró establecer para LayerNorm tampoco. Se deja
  como candidata explícitamente abierta, no como una tercera opción resuelta: sería
  necesario probar primero que $b$ (softmax-atención) es no-expansiva en alguna norma,
  bajo alguna condición sobre $\beta,W_q,W_k,W_v$ — no derivado aquí ni en ningún archivo
  de este proyecto todavía.

## Siguiente paso si se quiere perseguir

1. Formalizar en Coq el contraejemplo de inestabilidad ($F'(0)=1+\eta/T>1$ para el caso
   $N=2$ centrado) — aritmética real simple, mismo patrón que
   `coq/theories/LayerNormBound.v`; candidato limpio, sin partes del argumento retiradas
   por el chequeo adversarial.
2. Investigar la no-expansividad de $b$ (condición que la vía Krasnoselskii-Mann necesita
   y que este archivo dejó abierta) — es el mismo tipo de propiedad que LayerNorm no pudo
   demostrar para su propio Jacobiano; podría fallar por la misma razón, o no —no
   verificado en ninguna dirección todavía.
3. Si se persigue la Opción B (reemplazo) o una variante amortiguada real: repetir la
   derivación de la sección "Segundo y tercer orden" con $W_v=W_k$ impuesto
   explícitamente, ya que la identificación con $\mathrm{Cov}_w(V,C)$ del paper depende de
   esa restricción y no se sostiene en general.

## Veredicto para "ditching transformers/attention/softmax, piensa como matemático"

No hace falta ditchear softmax ni atención —el Apéndice C ya prueba que son la misma
matemática que las dos libertades usan, y esa matemática (Gibbs, log-sum-exp, memoria
asociativa) es más vieja que los Transformers—. Lo que sí hace falta ditchear es la
**ingeniería específica de cómo se conecta esa matemática al reloj temporal** (residual
vs. reemplazo vs. iteración promediada): (H1)/(H4) no son difíciles por culpa de softmax,
son difíciles por una elección de wiring —la conexión residual— que hereda la función
correcta (b, ya con toda la estructura de Hopfield/energía libre) pero no hereda el tipo
de iteración para el cual esa estructura ya tiene, desde 2020 (y en espíritu desde 1982),
un teorema de convergencia global genuino. Ese es el puente real: no un parche
arquitectónico nuevo, sino la identificación precisa de cuál pieza —de las que el propio
paper ya cita— sí encaja y cuál no.
