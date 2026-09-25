# Ditching la ingeniería de Transformers para la estabilidad rápida/la acotación casi segura: la energía de Hopfield ya
resuelve esto — pero para una recursión distinta a la que el paper usa

**Origen**: usuario pide, explícitamente, dejar de parchar las cuatro hipótesis del puente con trucos de
arquitectura de Transformers (LayerNorm, normalización espectral — la vía de
`sources/retracted-findings/acotacion-casi-segura-lambda-prime.md`, que un chequeo adversarial ya mostró
insuficiente) y en vez de eso volver a las dos libertades mismas, pensar como matemático,
buscar en fuentes propias e investigación independiente, considerar efectos de segundo y
tercer orden.

**Estatus (actualizado 2026-07-25, Coq-verificado)**: hallazgo estructural
verificado contra la literatura citada por el propio paper (Apéndice C) y contra un
teorema publicado (verificado independientemente término a término contra el PDF
fuente). El chequeo adversarial (2026-07-18) **confirmó y fortaleció** el resultado central
—al punto de producir un **contraejemplo explícito de inestabilidad para el propio ejemplo
trabajado del paper** (ver más abajo, sección "Por qué esto NO se aplica")— y corrigió
tres errores reales (un error de dimensión en el Hessiano, un uso indebido del Lema A1 de
Ramsauer como cota "gratis", y la afirmación original de "no-genericidad" de $b=0$, falsa
para el propio ejemplo del paper). **Coq-verificado 2026-07-25**:
`coq/theories/HopfieldResidualInstability.v` **COMPILA LIMPIO** vía `./coq/check.sh`
(0 `Admitted`, exit 0, sin errores) — y el resultado formalizado es **más fuerte** que el
argumento de linealización de esta sección: `repels_from_zero` prueba $|F(p)|>|p|$ para
**todo** $p\neq0$ (repulsión global desde el punto fijo, no sólo local), vía que
$\tanh$ es impar y de signo estrictamente igual a su argumento (`tanh_pos`/`tanh_neg`),
sin necesitar derivadas. El corolario `h1_fails_at_this_instance` cierra ambas piezas
(punto fijo en 0 + repulsión global) como un solo teorema. Sigue el proceso:
creativo → riguroso → adversarial (hecho) → **Coq (hecho)** → aplicación a `paper.md`
(no propuesta aún — requiere autorización explícita, ver §"Siguiente paso").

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
también a las cuatro hipótesis del puente del paper?**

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

Esto es, punto por punto, lo que la estabilidad rápida y la acotación casi segura piden —existencia+unicidad+estabilidad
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
**$p^*=0$ es un punto fijo repulsor, no atractor, para todo $\eta,T>0$.** Esto no es "la estabilidad rápida
no probada" para el ejemplo trabajado del propio paper — es **la estabilidad rápida falsa, con
demostración de una línea**, para la única instancia que el paper resuelve en forma
cerrada. El error de la versión original de esta sección era buscar la brecha en la
*existencia* (planteando "genéricamente $b\neq0$"); la brecha real, más grave, está en la
*estabilidad*, y aparece incluso en el caso más simple y más centrado que el paper tiene.

**Esto explica, con precisión matemática y con un contraejemplo verificado —no sólo "no
se ha probado"— por qué la estabilidad rápida es genuinamente difícil para la instancia del paper**: la
recursión residual, motivada por imitar la "conexión residual" de Vaswani (línea 147 lo
dice explícitamente), es —por la cancelación algebraica de arriba— ascenso de gradiente
sobre la parte no anclada de una energía cuya versión completa Ramsauer et al. sí saben
hacer descender globalmente. El paper heredó la función $b$ de Hopfield/atención, pero al
envolverla en "+$p_t$" en vez de dejarla reemplazar a $p_t$, invirtió el signo del término
que hacía que esa función tuviera un punto fijo atractor.

## La consecuencia constructiva: cerrar la estabilidad rápida/la acotación casi segura exige elegir, explícitamente, qué tipo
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
1/2/Lema A1 de Ramsauer et al. dando la estabilidad rápida y la acotación casi segura **como teoremas, genuinamente globales,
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

El chequeo adversarial de `retracted-findings/acotacion-casi-segura-lambda-prime.md` encontró que LayerNorm no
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
- El único lugar que sí depende exactamente de la forma residual es las cuatro hipótesis del puente mismas
  (Definición 7, línea 535, $x_{t+1}=F(x;\theta)$, con $F$ instanciado como la recursión
  residual) — que es, precisamente, lo que este archivo investiga.

## Chequeo adversarial (2026-07-18, agente independiente) — resumen y estatus por pieza

Corrido antes de cualquier aplicación a `paper.md`, mismo protocolo que en
`retracted-findings/acotacion-casi-segura-lambda-prime.md`. Resultado, pieza por pieza:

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

1. ✓ **HECHO (2026-07-25).** Formalizado en Coq: `coq/theories/HopfieldResidualInstability.v`,
   compila limpio vía `./coq/check.sh` (0 admits). Resultado obtenido es estrictamente más
   fuerte que lo planteado aquí — repulsión global ($|F(p)|>|p|$ para todo $p\neq0$), no
   sólo la linealización local $F'(0)>1$. Registrado en `coq/_CoqProject`.
2. ✓ **HECHO, pero antes de este archivo (2026-07-23).** La no-expansividad de $b$ (lo que
   la vía Krasnoselskii-Mann necesita) **ya está Coq-verificada**:
   `coq/theories/AttentionNonExpansive.v`, `nonexpansive_when_T_large` — $b$ es
   Lipschitz-1 (de hecho $\le|V_+-V_-|/(2T)$, cota uniforme para todo $p$) siempre que
   $2T\ge|V_+-V_-|$. Esta sección quedó desactualizada al no citarlo; corregido aquí. Esto
   es exactamente la pieza que le faltaba a la propuesta Krasnoselskii-Mann del chequeo
   adversarial — ver punto 5.
3. Si se persigue la Opción B (reemplazo) o una variante amortiguada real: repetir la
   derivación de la sección "Segundo y tercer orden" con $W_v=W_k$ impuesto
   explícitamente, ya que la identificación con $\mathrm{Cov}_w(V,C)$ del paper depende de
   esa restricción y no se sostiene en general. **Sigue abierto.**
4. **Aplicación a `paper.md` — no propuesta todavía, requiere autorización explícita.**
   Con el Coq listo, el candidato natural es una nota en §4.5 cerca de la estabilidad rápida/línea 563:
   no "estabilidad no probada" sino "estabilidad **falsa**, demostrado, para la instancia
   exacta que el Apéndice C ya resuelve en forma cerrada" — un fortalecimiento honesto del
   problema abierto existente (§5 ítem correspondiente a la estabilidad rápida), no una contradicción de
   nada ya afirmado (el paper nunca reclamó la estabilidad rápida probada para softmax). Ver la tabla L879
   ("Estabilidad de la capa rápida | Conjeturada") — este resultado la refina a "Conjeturada,
   falsa en el caso residual N=2 centrado; ver Opción C" en esa misma fila si se aplica.

5. **NUEVO (2026-07-25) — Opción C: relajación, no reemplazo ni residual crudo, motivada
   por una lectura de la propia tabla del paper.** Apéndice C, L1432, nombra **una** fórmula
   ($p_{t+1}=p_t+\eta b_t$) bajo cuatro columnas, pero dos de ellas no coinciden: "conexión
   residual" (Vaswani) coincide literalmente con esa fórmula; "relajación al equilibrio"
   (física estadística) **no** — relajación hacia un objetivo es
   $p_{t+1}=(1-\eta)p_t+\eta b_t$, no $p_t+\eta b_t$, y $b_t$ está definida como una
   cantidad absoluta (media posterior, promedio térmico), no un desplazamiento. Esta
   discrepancia entre dos columnas de la propia tabla —no una modificación propuesta desde
   afuera— es la razón mecánica exacta de la inestabilidad: sumar un objetivo directamente
   (en vez de moverse una fracción hacia él) sólo puede alejar cuando el objetivo tiene el
   mismo signo que la perturbación.

   **Verificado numéricamente (Python, no Coq todavía), caso $N=2$, $V_+=1,V_-=-1$:**
   - Forma residual del paper: diverge ($0.1\to7.83$ en 20 pasos, $\eta=0.5,T=1$) —
     consistente con `HopfieldResidualInstability.v`.
   - Forma de relajación, $T=1$ (frontera exacta $2T=|V_+-V_-|$): convergencia sólo débil/
     sub-geométrica ($0.1\to0.036$ en 2000 pasos) — punto fijo marginal, $b'(0)=1$ exacto
     en ese caso límite.
   - Forma de relajación, $T=2$ (estrictamente dentro de la condición ya probada en
     `AttentionNonExpansive.v`, $2T>|V_+-V_-|$): convergencia **geométrica** ($2.0\to5\times10^{-8}$
     en 59 pasos, $\eta=0.5$).

   **Por qué el candidato de ayer (voltear el signo de $\eta b_t$) era más débil**: no
   estaba motivado por ninguna lectura existente del paper, y sólo daba contracción
   *puntual* ($|G'(p)|<1$ para cada $p$ finito, no uniforme). La Opción C, en cambio, para
   $2T>|V_+-V_-|$ estricto, da $G(p):=(1-\eta)p+\eta b(p)$ con
   $|G'(p)|\le(1-\eta)+\eta\cdot\frac{|V_+-V_-|}{2T}=1-\eta\big(1-\frac{|V_+-V_-|}{2T}\big)<1$
   **uniformemente** (factor de contracción constante, no dependiente de $p$) — Banach
   directo, más simple que Krasnoselskii-Mann general, y reutiliza exactamente la cota ya
   Coq-verificada en `AttentionNonExpansive.v` sin hipótesis nueva.

   **Estatus (actualizado 2026-07-26): creativo + riguroso + adversarial + Coq, los
   cuatro hechos.** Chequeo adversarial (agente independiente, 2026-07-26): **SOBREVIVE**
   — verificó la derivada $dG/dp=(1-\eta)+\eta\,db/dp$ desde cero, confirmó que el
   argumento no depende del signo de $db/dp$ (inmune al bug de "sólo un lado de la cota"
   que otros chequeos de este archivo ya atraparon antes), confirmó que Banach aplica
   limpio sobre $\mathbb{R}$ (completo, sin circularidad), y confirmó que el comportamiento
   numérico en la frontera $T=1$ (convergencia lenta, no divergencia) es exactamente lo que
   predice un punto fijo marginal, no un indicio de error. Único ajuste: el rango de $\eta$
   se amplía de $(0,1)$ a $(0,1]$ sin pérdida ($\eta=1$ colapsa a la Opción B, ya cubierta
   por `AttentionNonExpansive.v`).

   **Coq: `coq/theories/RelaxationContraction.v` — COMPILA LIMPIO** (`./coq/check.sh`,
   0 `Admitted`, 2026-07-26; registrado en `_CoqProject`). Prueba `dG_contraction`: la cota
   de derivada $|dG(p)|\le1-\eta(1-|V_+-V_-|/(2T))<1$ para **todo** $p$, bajo
   $2T>|V_+-V_-|$ estricto — exactamente la cota infinitesimal que el argumento de Banach
   necesita (el paso de elevarla a convergencia global/geométrica vía el teorema del valor
   medio queda explícitamente **no mecanizado**, mismo criterio de honestidad que
   `AttentionNonExpansive.v`). También `contraction_factor_lt_1` (el margen es
   estrictamente menor a 1, no sólo $\le1$) y `G_fixed_point_at_zero` (mismo punto fijo
   $p^*=0$ que `HopfieldResidualInstability.v`, para valores centrados).

   Nota de depuración real (deja constancia para futuras sesiones): dos bugs de jsCoq
   costaron la mayor parte del tiempo de esta pasada, ninguno matemático — (i) `nra` falla
   con "Cannot find witness" sin ubicación útil si falta *cualquiera* de dos asserts
   intermedios casi-redundantes (`Habs_nn` y `Hpos`) antes de una llamada final, aunque el
   objetivo sea idéntico sin uno de ellos; (ii) `Rabs_maj2` no existe en este stdlib —
   sustituido por una prueba directa vía `Rle_or_lt` + `Rabs_left`/`Rabs_pos`. Ambos
   documentados en el propio archivo `.v`.

   Candidato más prometedor que la Opción B (conserva la lectura de "paso pequeño hacia el
   equilibrio" que Opción B pierde) y más limpio que el intento anterior de sólo voltear el
   signo (motivado por la propia tabla del paper, no por una modificación ad hoc).
   **Todavía no propuesto**: aplicación a `paper.md` — requiere autorización explícita,
   misma disciplina que el resto de este archivo.

## 2026-07-26 — ¿la inestabilidad N=2 generaliza a N general? Hallazgo negativo,
Coq-verificado — **aplicado a `paper.md` (2026-07-27)**

**Estatus final**: creativo + riguroso + adversarial (con correcciones aplicadas) + Coq +
**aplicado**. Una oración nueva en la "Conclusión" de §4.5.10, justo después de la
Observación 9, cita `HopfieldInstabilityCounterexampleN3.v` explícitamente y aclara que la
inestabilidad de Observación 9 no generaliza a `R≥3` — previene la lectura errónea de que
Observación 9 dice algo sobre la atención *softmax* en general, no sólo sobre el caso
$N=2$ trabajado. Autorizado explícitamente como parte de una integración en cuatro pasos.

**Pregunta, motivada por el propio usuario**: `HopfieldResidualInstability.v` prueba
repulsión global ($|F(p)|>|p|$ para todo $p\neq0$) sólo para el caso N=2 exacto del
ejemplo trabajado del paper (2 regiones, $V_\pm=\pm1$, claves en $\pm1$, forma cerrada
$b(p)=\tanh(p/T)$). La Definición 1 general tiene $R$ regiones,
$b=\sum_iw_iV_i$, $w_i=e^{\langle N(p),C_i\rangle/T}/Z(p)$. ¿Sobrevive la inestabilidad a
$R$ general? Sub-caso tratable elegido (siguiendo la sugerencia del propio encargo): $p$
escalar, $R$ regiones con claves y valores escalares generales $C_i,V_i$ — sigue siendo
una generalización genuina de N=2 (que es exactamente $R=2$ de este mismo sub-caso, con
$C_1=1,C_2=-1$ fijas).

**Corrección tras chequeo adversarial (2026-07-26, agente independiente).** La versión
original de esta sección afirmaba que centrado forzaba inestabilidad incondicional
también en $N=2$, vía un error algebraico real: escribía que la covarianza era
proporcional a $(V_+)^2\ge0$ (no-negativa por construcción), cuando en realidad, con
claves fijas $C_+=+1,C_-=-1$ y valores centrados $V_-=-V_+$: $\mathrm{Cov}(C,V)=
\tfrac12[(1)(V_+)+(-1)(-V_+)]=V_+$ — **lineal** en $V_+$, de signo igual al de $V_+$, no
un cuadrado. La supuesta contradicción entre centrado y el "Case B" de
`AttentionStabilityExactCriterionN2.v` ($V_+<V_-$, localmente estable) también era incorrecta: sustituyendo
$V_-=-V_+$ en $V_+<V_-$ da $V_+<-V_+$, i.e. $V_+<0$ — una condición perfectamente
satisfactible (p. ej. $V_+=-1,V_-=1$), no "$V_+<0<V_+$" como afirmaba la versión original.
**Consecuencia real:** centrado **ya era compatible con estabilidad local en $N=2$**,
vía el sign-flip trivial del ejemplo del paper ($V_+=-1,V_-=1$ en vez de $V_+=1,V_-=-1$),
usando maquinaria Coq ya existente y compilada (`AttentionStabilityExactCriterionN2.v`'s Case B, con
$p_0=0$). Lo que el contraejemplo $N=3$ de abajo aporta **no es la primera instancia**
de centrado+estable — es una **ruta estructuralmente distinta** hacia el mismo tipo de
resultado (vía una correspondencia clave↔valor de tres vías genuinamente nueva en $N\ge3$,
no un sign-flip de un parámetro único), y la afirmación real y sobreviviente de esta
sección es más angosta que la original: no que "centrado fuerza inestabilidad en N=2
incondicionalmente" (falso), sino que el **Case A** específico del paper ($V_+>V_-$, la
única instancia que Apéndice C resuelve en forma cerrada) generaliza mal — para $N\ge3$
hay instancias centradas con la MISMA estructura cualitativa (mean(V)=0, keys/values
"opuestos" por pares) que aun así son estables, algo que a $N=2$ sólo se logra invirtiendo
qué valor va con qué clave, no manteniendo la asignación del Apéndice C y sólo cambiando
$N$.

**Para $R=3$, centrado y covarianza son cantidades independientes** — hay un grado de
libertad (qué valor va emparejado con qué clave, entre tres) que N=2 no tiene. Verificado
primero numéricamente en Python (`/tmp` scratch, no committeado): búsqueda aleatoria sobre
$R\in\{3,4\}$ con $\mathrm{mean}(V)\approx0$ encontró, de inmediato (primer intento con
semilla fija), tanto (a) puntos $p$ donde $b(p)$ y $p$ tienen signos opuestos —el argumento
"signo-coincide-siempre" que hacía calculus-free la prueba N=2 se rompe— como (b) instancias
concretas con $\mathrm{Cov}(C,V)<0$ pese a $\mathrm{mean}(V)=0$ exacto, confirmando que
$F'(0)=1+\eta\,\mathrm{Cov}_w(C,V)/T$ puede ser $<1$ (localmente **estable**, no inestable)
incluso en el punto fijo centrado.

**Coq-verificado (`coq/theories/HopfieldInstabilityCounterexampleN3.v`, COMPILA LIMPIO, 0
`Admitted`, dos corridas independientes de `./check.sh`)**: contraejemplo concreto, N=3,
totalmente racional — $C=(1,1,-2)$, $V=(1,-2,1)$, $T=1$. $\mathrm{mean}(V)=0$ (punto fijo
centrado sobrevive, `bN3_fixed_point : bN3 0 = 0`, calculus-free, evaluación directa ya que
los tres logits se anulan en $p=0$). Derivada `bN3_deriv_at_0 : derivable_pt_lim bN3 0 (-1)`
— **negativa** (calculada vía regla del cociente de Coq.Reals sobre la forma cerrada de 3
términos, sin usar maquinaria general de sumas indexadas, para evitar el riesgo de
generalización de variables de sección entre archivos y mantener el estilo autocontenido de
este proyecto). Consecuencia, `FN3_deriv_at_0`: $F'(0)=1-\eta$, y
`local_stability_at_0_N3`: $|1-\eta|<1$ para $0<\eta<2$ — **punto fijo localmente atractor**,
lo opuesto exacto de lo que N2 da siempre para valores centrados. Cierre,
`generalization_fails`, empaqueta las tres piezas (punto fijo + derivada + rango de $\eta$
estable) como un único teorema.

**Qué NO se afirma**: esto no dice que "N general es siempre estable" tampoco —
$\mathrm{Cov}(C,V)$ puede forzarse positiva igual de fácil con otra elección de $C,V$ (p.ej.
$C=V$ da $\mathrm{Cov}=\mathrm{Var}\ge0$), así que N general es genuinamente mixto: el signo
de $\mathrm{Cov}_w(C,V)$ es una cantidad libre, dependiente de la instancia, no una garantía
estructural en ninguna dirección. Esto generaliza — no contradice — la dicotomía Case
A/Case B que `AttentionStabilityExactCriterionN2.v` ya encontró para N=2 con valores NO centrados; lo nuevo
aquí es que para $R\ge3$ la dicotomía sobrevive incluso bajo la restricción "centrado" que en
N=2 la eliminaba por completo.

**Nota de depuración real (deja constancia)**: un intento inicial de `apply
derivable_pt_lim_mult` contra un RHS con valor numérico ya sustituido (p.ej.
`Ci/Tt*Vi + 1*0`, asumiendo `exp(0*Ci/Tt)=1` de antemano) falla en unificación —el
enunciado del lema tiene `f x0` en la conclusión ($=\exp(0\cdot C_i/T)$ aquí), que no es
sintácticamente el literal `1`; la unificación no ejecuta `exp_logit_zero` por sí sola. Fix:
suministrar `f,g` explícitos a `derivable_pt_lim_mult` (sin unificación de orden superior),
dejar que el RHS salga en su forma general, y sólo entonces `rewrite exp_logit_zero`.
Documentado en el propio archivo `.v` (`val_term_deriv`).

**Estatus**: creativo (sub-caso tractable identificado) + riguroso (fórmula
$b'(0)=\mathrm{Cov}_w(C,V)/T$ ya Coq-verificada en general por
`FluctuationDissipation.v`, citada aquí no re-derivada) + numérico (Python, confirma antes
de tocar Coq) + **Coq (hecho, 2026-07-26)** + **chequeo adversarial (hecho, 2026-07-26,
agente independiente): SOBREVIVE CON CORRECCIONES**. El veredicto encontró un error real
de álgebra en la sección de arriba (ya corregido inline: la covarianza es lineal en $V_+$,
no proporcional a $(V_+)^2$; centrado no fuerza inestabilidad incondicional en N=2) — los
teoremas Coq mismos (aritmética, compilación, cero admits) fueron confirmados correctos de
forma independiente y no cambiaron. Cualquier aplicación a `paper.md` sigue requiriendo
autorización explícita adicional; no se ha tocado `paper.md`.

## Veredicto para "ditching transformers/attention/softmax, piensa como matemático"

No hace falta ditchear softmax ni atención —el Apéndice C ya prueba que son la misma
matemática que las dos libertades usan, y esa matemática (Gibbs, log-sum-exp, memoria
asociativa) es más vieja que los Transformers—. Lo que sí hace falta ditchear es la
**ingeniería específica de cómo se conecta esa matemática al reloj temporal** (residual
vs. reemplazo vs. iteración promediada): la estabilidad rápida/la acotación casi segura no son difíciles por culpa de softmax,
son difíciles por una elección de wiring —la conexión residual— que hereda la función
correcta (b, ya con toda la estructura de Hopfield/energía libre) pero no hereda el tipo
de iteración para el cual esa estructura ya tiene, desde 2020 (y en espíritu desde 1982),
un teorema de convergencia global genuino. Ese es el puente real: no un parche
arquitectónico nuevo, sino la identificación precisa de cuál pieza —de las que el propio
paper ya cita— sí encaja y cuál no.

## NUEVO (2026-07-26) — Coq de la cota general-N de $\|\partial b/\partial p\|_{op}$: el
## paso Popoviciu, formalizado; Cauchy-Schwarz/norma-operador, gap identificado

**Tarea**: `AttentionNonExpansive.v` (N=2, valores $V_+,V_-$ generales) declara en su
propio encabezado que formaliza sólo "la instancia concreta N=2" de la cota general
derivada en `sources/network-science-combinatorial-bridge.md`, sección "Resuelto: la
no-expansividad de $b$, derivada desde cero". Esta sesión revisó si esa cota general-N
($\|\partial b/\partial p\|_{op}\le(1/T)\|W_q\|\|W_k\|\|W_v\|R_E^2$) ya estaba
correctamente derivada y cruzada, y si el gap Coq real (general-N, no sólo N=2) era
formalizable.

**Paso 1 — confirmación, sin re-derivar.** La derivación de
`network-science-combinatorial-bridge.md` (líneas ~161–192) y su verificación cruzada
contra `gaps-demostrados.md` Lema 1 (líneas 51–71) ya estaban hechas y son correctas: dos
vías independientes (identidad de covarianza vía Apéndice C L1463 vs. cota directa del
Jacobiano del softmax de Gao & Pavel 2017) llegan a la misma cota salvo un factor 2
explicado ($1/T$ vs. $1/2T$), exactamente la clase de coincidencia que corrobora sin ser
circular. No se encontró ningún gap en esa parte — no hacía falta re-derivar nada, tal
como anticipaba la tarea.

**Paso 2 — qué de la cadena es Coq-formalizable con lo que este proyecto ya tiene.** La
cadena tiene tres eslabones: (i) $\partial b/\partial N=(1/T)\mathrm{Cov}_w(V,C)$ (dado,
identidad del Apéndice C, mismo estatus que $\tanh'$ en `AttentionNonExpansive.v`); (ii)
Cauchy-Schwarz sobre vectores $u^\top V, v^\top C$ para pasar de norma-operador de la
covarianza matricial a un producto de dos varianzas *escalares* — este paso requiere
genuinamente una noción de norma de operador / vectores $\mathbb{R}^d$, que este proyecto
**no tiene** (ni `Coquelicot` ni `mathcomp`/`ssralg` están entre las dependencias de
`coq/_CoqProject`; sólo `Reals` + `sum_f_R0` sobre escalares, el mismo patrón que
`FluctuationDissipation.v`, `ThreeReadingTable.v`, etc. usan en todo el proyecto); (iii)
Popoviciu, $\mathrm{Var}(X)\le(\mathrm{rango}(X)/2)^2$ para cualquier distribución de
soporte acotado — esto **sí** es una afirmación autocontenida sobre sumas finitas de
reales, exactamente el patrón `sum_f_R0` ya usado en el proyecto, sin necesitar álgebra
lineal alguna.

**Decisión de alcance**: formalizar (iii) completo y honestamente, dejar (i) y (ii)
explícitamente no mecanizados (documentado en el encabezado del `.v`), en vez de forzar
una formalización parcial y rota de la cadena completa — exactamente el criterio de
alcance que pedía la tarea ("a smaller, fully-verified piece beats a larger, broken one").

**Coq: `coq/theories/PopoviciuVarianceBound.v` — COMPILA LIMPIO**
(`./coq/check.sh theories/PopoviciuVarianceBound.v`, exit 0, 0 `Admitted` reales — la
única ocurrencia de la palabra "Admitted" en el archivo es dentro de un comentario de
estado, verificado con `grep -n`). Teorema principal: `popoviciu_variance_bound`, para
una muestra finita ponderada $X_0,\dots,X_n$ (índice `nat`, estilo `sum_f_R0` como en
`FluctuationDissipation.v`) con pesos $w_i\ge0$, $\sum w_i=1$, y $m\le X_i\le M$ para
todo $i$:
$$\mathrm{Var}_w(X):=\sum_i w_i(X_i-\mathrm{mean}_w(X))^2 \le \left(\frac{M-m}{2}\right)^2.$$
Lemas auxiliares probados en el camino (sin admits): `wmean_bounds` (la media ponderada
cae dentro de $[m,M]$), `wvar_identity` (identidad $\mathrm{Var}=\mathbb{E}[X^2]-\mathrm{mean}^2$),
`wsq_sum_bound` (cota término a término $X_i^2\le(m+M)X_i-mM$, sumada). Más los helpers
genéricos `sum_f_R0_scal/plus/minus/ext/le`, el último (`sum_f_R0_le`, monotonía de la
suma finita) nuevo respecto al set ya existente en `FluctuationDissipation.v`.

**Nota de depuración real (mismo tipo de bug que documentó `RelaxationContraction.v`,
recurrente en este jsCoq)**: `nra` de este stdlib **no puede probar ni siquiera
$0\le(a-b)(a-b)$ directamente** ("Cannot find witness", sin ubicación útil) — aislado con
un archivo de prueba de una línea antes de tocar el archivo principal. La cota
AM-GM final ($ab\le((a+b)/2)^2$, la última pieza del argumento Popoviciu) también falla
con `nra` puro por la misma razón, pero **si se le da el testigo de no-negatividad del
cuadrado explícitamente** (vía `Rle_0_sqr` + `unfold Rsqr`, no por `nra` buscándolo solo)
entonces `nra` cierra el resto sin problema. Documentado en el encabezado del `.v` para
que la próxima sesión no vuelva a perder tiempo con el mismo síntoma.

**Registrado en `coq/_CoqProject`.** No se tocó `manuscript/paper.md`, ni se propone
ninguna edición ahí — sólo la parte creativa+rigurosa+Coq de la disciplina de este
archivo, tal como pedía la tarea.

**Actualización (2026-07-27): (ii) mayormente cerrado, sin necesitar la dependencia.**
Instrucción del usuario: "add library". Investigado primero si añadir `Coquelicot`/
`mathcomp` era viable — **no lo es en este entorno**: jsCoq 0.17.1 sólo trae seis paquetes
precompilados (`init`, `coq-base`, `coq-arith`, `ltac2`, `coq-reals`, `coq-collections`),
sin contribs de terceros, y compilar uno desde la fuente necesitaría `coqc` nativo para
generar el `.coq-pkg` — confirmado ausente en este entorno, la misma restricción de todo
el proyecto. En vez de eso: el contenido matemático real de (ii) —una vez que la norma de
operador se prueba contra vectores unitarios $u,v$ ($X:=u^\top V$, $Y:=v^\top C$)—
colapsa exactamente a la **desigualdad de Cauchy-Schwarz ponderada** para variables
escalares bajo pesos softmax, $\mathrm{Cov}_w(X,Y)^2\le\mathrm{Var}_w(X)\cdot
\mathrm{Var}_w(Y)$ — un hecho de suma finita, expresable en `sum_f_R0`, que **no** necesita
ninguna librería, igual que Popoviciu. **Formalizado desde cero** en
`PopoviciuVarianceBound.v` (nueva sección `WeightedCauchySchwarz`, agregada tras
`Section Popoviciu`): dos lemas genéricos nuevos sobre `sum_f_R0` (suma de no-negativos es
no-negativa; suma de no-negativos = 0 implica cada término = 0, ambos por inducción
explícita en `k`, mismo patrón que `sum_f_R0_le`), el caso degenerado
$\mathrm{Var}_w(Y)=0\Rightarrow\mathrm{Cov}_w(X,Y)=0$ (vía `Rmult_integral`, sin depender
de `nra` para la sustitución), la identidad cuadrática
$0\le\mathrm{Var}_w(X)-2t\,\mathrm{Cov}_w(X,Y)+t^2\mathrm{Var}_w(Y)$ para todo $t$
(expansión término a término, mismo estilo que `wvar_identity`), y el teorema principal
`weighted_cauchy_schwarz` vía sustituir $t:=\mathrm{Cov}_w(X,Y)/\mathrm{Var}_w(Y)$ en el
caso no degenerado. **Compila limpio** (`./check.sh`, exit 0, 0 admits reales, confirmado
en corridas independientes). Lo único que sigue sin mecanizar, y es un hueco real pero
mucho más angosto que antes: empaquetar esta desigualdad escalar como un enunciado sobre
la norma de operador misma (la definición como supremo sobre vectores unitarios) — sólo
ese paso de empaquetado seguiría necesitando maquinaria de espacios vectoriales.

---

## 2026-07-26 (sesión adicional) — Opción C: de cota de derivada a contracción global de Lipschitz

**Objetivo de esta sesión**: cerrar el hueco explícitamente dejado abierto por
`RelaxationContraction.v` (2026-07-26, sección anterior de este mismo archivo): esa
prueba sólo cubre `dG_contraction`, una cota sobre la **derivada** $dG(p)$ dada como
expresión cerrada, no conectada a la maquinaria de diferenciabilidad de Coq — el propio
encabezado del archivo dice textualmente "lifting a pointwise derivative bound to an
actual global Lipschitz / Banach fixed-point conclusion... is standard calculus... taken
as given, not mechanized in Coq in this file". Sin ese paso, Banach no aplica
formalmente: hace falta $|G(p)-G(q)|\le k|p-q|$ para el mismo $k<1$, para **todo**
$p,q\in\mathbb{R}$, no sólo infinitesimalmente.

**Camino explorado primero (Path B, algebraico) — descartado por ser más largo, no por
ser falso.** La ruta algebraica $|\tanh a-\tanh b|\le|a-b|$ vía la fórmula de resta
$\tanh a-\tanh b=\sinh(a-b)/(\cosh a\cosh b)$ se reduce, verificado numéricamente en
Python primero (instrucción explícita de la tarea, dado que un intento anterior de una
sesión previa ya había producido una cota falsa por descuido — $|\sinh z|\le\cosh a\cosh
b$ sin el factor $|z|$, contraejemplo $a=1,b=-1$), a la cota correcta
$|\sinh z|\le|z|\cosh a\cosh b$ (confirmada: `max diff <= 0` sobre 20000 pares
aleatorios). Pero esa cota se reduce a su vez, vía la identidad de ángulo mitad, a
$\tanh x\le x$ para $x\ge0$, que se reduce a $e^{2x}\le(1+x)/(1-x)$ en $[0,1)$ — una
desigualdad trascendente genuina sin atajo encontrado que evite cálculo o un logaritmo
(y `ln_le` no existe en este stdlib jsCoq, ya documentado en memoria del proyecto). Se
abandonó esta ruta por alcance, no por error matemático.

**Camino tomado: Path A, mecanizar diferenciabilidad de verdad.** Se confirmó primero,
vía `Check` contra los `.vo` compilados de `coq-reals` bajo jsCoq (no hay `coqc`/`opam`
nativo en este entorno para leer el `.v` fuente directamente — sólo bytecode), que
Coq.Reals trae **todos** los primitivos necesarios: `derivable_pt_lim_exp`, `_comp`,
`_plus`, `_minus`, `_div`, `_scal`, `_const`, `_id`, `_ext`, y el teorema del valor medio
en forma de Lagrange `MVT_cor2` (firma real confirmada por `Check`, no supuesta:
`exists c, f b - f a = f' c * (b - a) /\ a < c < b` — el orden de los conjuntos no es el
que uno adivinaría). Con esos primitivos, Path A resultó **más corto** que terminar Path
B, no más largo.

**Coq: `coq/theories/RelaxationGlobalContraction.v` — COMPILA LIMPIO**
(`./coq/check.sh theories/RelaxationGlobalContraction.v`, exit 0, 0 `Admitted`,
2026-07-26; registrado en `_CoqProject`). Requiere sólo `Libertad.RelaxationContraction`
(que a su vez arrastra `HopfieldResidualInstability` — importar ambos directamente
duplica `mytanh` vía el inliner de `check.sh` y falla con "mytanh already exists"; nota
para futuras sesiones). Reutiliza `G`, `dG`, `battn`, `dbattn`, `dG_contraction`,
`contraction_factor_lt_1`, `G_fixed_point_at_zero` de `RelaxationContraction.v` sin
redefinirlos — vía `Check` se confirmó que `battn`/`dbattn` generalizan a 4 argumentos
(`Vplus Vminus T p`, **sin** `eta`, ya que no lo usan) mientras que `G`/`dG` generalizan a
5 (sí incluyen `eta`) — un error de invocación con `eta` de más en `battn`/`dbattn` fue
el primer bug real que salió al compilar.

Teoremas nuevos, en orden de dependencia:
- `mytanh_derivable`: `derivable_pt_lim mytanh y (1 - mytanh y * mytanh y)` — la
  derivada de `mytanh` conectada de cero a la maquinaria real de Coq (regla de la
  cadena sobre `exp`, luego regla del cociente vía `derivable_pt_lim_div`), primera vez
  en este código base que esto se hace (contraste explícito: `AttentionNonExpansive.v` y
  `RelaxationContraction.v` la toman como dada, por diseño).
- `battn_derivable`, `G_derivable`: la regla de la cadena/suma/escala eleva ese hecho
  hasta `battn` y hasta `G`, aterrizando **exactamente** en las formas cerradas `dbattn`
  y `dG` ya definidas — es decir, esas expresiones cerradas **de verdad son** las
  derivadas, no sólo cotas plausibles.
- `G_lipschitz_ordered` y el teorema principal `G_global_lipschitz`: aplicando
  `MVT_cor2` a `G` con su derivada ya verificada, y acotando el punto testigo con
  `dG_contraction` (ya probado), se obtiene
  $$|G(p)-G(q)|\le\Big(1-\eta\big(1-\tfrac{|V_+-V_-|}{2T}\big)\Big)\,|p-q|\quad\forall p,q\in\mathbb{R}$$
  — la **misma** constante que `dG_contraction`, ahora una cota de Lipschitz global de
  verdad. Esto es exactamente lo que necesita Banach.
- Bonus, `G_iterate_geometric_bound`: en vez de invocar un teorema de Banach genérico
  (no disponible en la base de Coq de este proyecto), se prueba por inducción directa
  sobre `n` que $|G^n(p_0)|\le k^n|p_0|$ para todo $n$, usando `G_global_lipschitz` más
  el punto fijo centrado `G(0)=0` (`G_fixed_point_at_zero`, reutilizado). Esta es la
  conclusión concreta de "converge geométricamente" que necesitaba el candidato Opción C
  — ahora mecanizada, no sólo numérica (la sesión anterior sólo tenía la evidencia
  Python: $2.0\to5\times10^{-8}$ en 59 pasos).

**Qué sigue sin mecanizar**: un teorema de Banach genérico sobre espacios métricos
completos arbitrarios (no está en la base de Coq de este proyecto, y no hacía falta —
sólo la instancia concreta $\mathbb{R}$/centrado en 0 que usa el ejemplo del paper). La
unicidad del punto fijo (no sólo la convergencia a 0) es un corolario fácil de
`G_global_lipschitz` pero no se enunció como teorema aparte por no haber sido pedida y
porque `G_iterate_geometric_bound` ya da la afirmación más fuerte y constructiva.

**Notas de depuración reales para la próxima sesión (ninguna matemática, todas de
mecánica jsCoq)**:
1. Requerir `Libertad.HopfieldResidualInstability` Y `Libertad.RelaxationContraction` en
   el mismo archivo duplica el contenido del primero (el segundo ya lo arrastra) y falla
   con "mytanh already exists" — requerir sólo el más específico.
2. `derivable_pt_lim_div f1 f2 x l1 l2 ...` cuando `f1`/`f2` son lambdas literales (no
   variables ligadas) deja redexes beta sin reducir dentro del valor de la derivada
   (`(fun x=>...) y` en vez de la forma reducida) — un `rewrite` posterior con la forma
   ya reducida falla con "Found no subterm matching" aunque `Check`/la salida impresa
   muestren la forma ya reducida (el *printer* sí betarreduce para mostrar, el término
   interno no). Arreglo: `cbv beta in H.` inmediatamente después de obtener la hipótesis,
   antes de cualquier `rewrite` sobre ella.
3. Mismo bug de `nra` "Cannot find witness" que ya documentaron `RelaxationContraction.v`
   y `PopoviciuVarianceBound.v` esta misma sesión (van tres veces): para
   $0\le1-\eta(1-B)$ con $\eta\in(0,1]$ y $B<1$, `nra` sin ayuda falla; se resolvió
   evitándolo del todo con una cadena explícita de `assert`s lineales
   ($\eta(1-B)\le1\cdot(1-B)$ vía `Rmult_le_compat_r`, luego `lra` puro) en vez de
   confiar en que `nra` encuentre el testigo cuadrático solo.
4. `MVT_cor2`'s firma real (confirmada por `Check`, no por documentación externa) tiene
   los dos conjuntos en el orden `f b - f a = f' c * (b-a) /\ a < c < b` — el orden
   contrario al que se adivinaría por convención matemática habitual.

No se tocó `manuscript/paper.md`. Tarea explícitamente Coq-only.

## 2026-07-26 (agente de auditoría) — ¿Qué se rompe si Definición 1 se reescribe entera a la forma de relajación?

**Encargo**: auditoría pura, sin editar `paper.md` ni proponer texto de reemplazo —
¿qué pasajes de `paper.md` dependen específicamente de la forma aditiva
$p_{t+1}=p_t+\eta b_t$ de Definición 1, frente a los que son agnósticos al cableado?
Contraste explícito con la opción más segura, ya recomendada por
`reviews/content/FAST_SLOW_THRESHOLD_FINDINGS_INTEGRATION_PLAN.md` (Prioridad 2): una subsección
paralela §4.5.7bis en vez de tocar Definición 1.

**Método**: grep de toda ocurrencia de la fórmula/"conexión residual"/"recursión
aditiva" en `paper.md`, lectura de cada una con ≥15 líneas de contexto, clasificación en
(a) independiente del cableado, (b) depende en la prosa pero no en la matemática, (c)
depende y la demostración subyacente necesita rehacerse.

### Tabla de auditoría

| # | Pasaje | Líneas | Categoría | Nota |
|---|---|---|---|---|
| 1 | Definición 1 (fórmula misma) | 145,147 | — | sitio del cambio, no "afectado" |
| 2 | Observación 1bis (Price, "a un instante fijo") | 184–194 | **(a)** | explícitamente estático; verificado |
| 3 | §2.2 auto-destilación, $p_{t+1}=(1-\lambda')p_t+\lambda'p'_t+\eta b_t$ | 202–211 | **(b)** | ver nota abajo — álgebra sí funciona como caso particular, pero requiere reinterpretar $p'_t$ |
| 4 | Proposición 3 (juego afín bilateral) | 366–389 | **(a)** | mapa $v_{t+1}=au_t+v_0$ genérico, no usa Definición 1 en absoluto |
| 5 | Proposición 4 (continuación lineal) | 418–436 | **(a)** | "$F$ el mapa acoplado de §2.2", $C^1$ genérico; Jacobiano $J=\partial F/\partial p$ agnóstico |
| 6 | la estabilidad rápida enunciado, Lema 2, Hecho 5, Teorema 1, Proposición 6/7, Definición 8/9 | 563–769, 1933–1940 | **(a)** | todo sobre $F(x;\theta)$ genérico $C^1$; ninguna demostración usa la forma aditiva explícitamente |
| 7 | §4.5.1 "El umbral rápido-lento, con nombre" (párrafo nuevo esta sesión) | 578–597 | **(c)** | dice el segundo eje (relajar el cableado) "sigue abierto" — dejaría de ser cierto |
| 8 | Proposición 8 (persecución-evasión LQ) | 787–845 | **(a)** | fórmula propia $x_P^{t+1}=a_0x_E^t+\theta_P$, sin término $+x_P^t$; confirma la reclamación previa de este archivo, no la tomo de fe |
| 9 | Tabla las cuatro hipótesis del puente para softmax, fila la estabilidad rápida | 994 | **(c)** | "la contracción local... no implica globalidad" — Opción C la actualiza (parcial, $N=2$) |
| 10 | Tabla las cuatro hipótesis del puente, fila la Lipschitz global de los campos | 995 | **(c)** | cita **literalmente** "la estructura residual $x_{t+1}=x_t+\eta b_t$" como la razón de que Lipschitz global no esté probado — bajo relajación, $dF/dp=(1-\eta)+\eta\,db/dp$ es acotada por construcción vía `AttentionNonExpansive.v`; la Lipschitz global de los campos probablemente se resuelve también, no sólo la estabilidad rápida |
| 11 | Tabla las cuatro hipótesis del puente, fila de la acotación casi segura | 997 | **(c)** | "acumulación residual... puede derivar sin acotación" — bajo relajación con $\eta\in(0,1]$, $p_{t+1}$ es combinación convexa de $p_t$ y $b_t$ (acotado, promedio de $V$): la acotación casi segura se vuelve casi gratis, no sólo abierta |
| 12 | Observación 9 + Apéndice K.23 (corregido 2026-08-19, decía "G.17"; criterio exacto la estabilidad rápida, $N=2$) | 999–1006, 2069–2086 | **(c)** | la demostración entera deriva $F'(p^*)=1+\eta\,db/dp$ desde la forma aditiva; bajo relajación es $(1-\eta)+\eta\,db/dp$, cálculo distinto — pero ya rehecho este sesión en `RelaxationContraction.v`/`RelaxationGlobalContraction.v`, así que el trabajo duro ya está hecho, falta trasladarlo a prosa |
| 13 | Apéndice C, tabla de tres lecturas, fila "actualización" + entrada glosario $b$ | 1379, 1453 | **(b)** | la fila hoy es **internamente inconsistente** (columna "conexión residual" y columna "relajación al equilibrio" no describen la misma fórmula) — reescribir a la forma de relajación no sólo no rompe nada, **arregla** una inconsistencia preexistente que es, de hecho, el origen mismo de la Opción C |
| 14 | Apéndice D, lectura autoregresiva ("vida como secuencia") | 1539 | **(b)** | cosmético; el propio texto ya dice "nada del cuerpo depende de esta lectura" |
| 15 | Apéndice F, Proposición 5 (AC = atención a $T\to0$) + prosa siguiente | 1741–1770 | **(b)** | hoy dice "el AC reemplaza el estado ($p_{t+1}=b$); la conexión residual es la versión suave" — bajo relajación, $\eta=1$ da **exactamente** $p_{t+1}=b$: el puente se vuelve más limpio (un solo parámetro $\eta$ interpola reemplazo duro ↔ nada), no más débil |
| 16 | Denoiser de difusión (Apéndice C) | 1486–1506 | **(a)** | "instanciada con dos regiones... $\hat x_t(x)=\tanh(x/t)$" — es sobre el valor estático de $b$, nunca menciona $p_{t+1}$; verificado directamente, confirma la reclamación previa |

**Conteo**: (a) 8 pasajes/bloques, (b) 5 pasajes, (c) 5 pasajes (de los cuales 4 ya
tienen la matemática nueva hecha en Coq esta sesión — sólo falta #7, el párrafo de
prosa de §4.5.1, que es puramente descriptivo).

### Verificación directa de las dos reclamaciones que el encargo pidió no dar por
buenas

**Proposición 3/4/8 — confirmado, agnóstico al cableado.** Prop. 3 es un juego afín
bilateral $v_{t+1}=au_t+v_0$ que nunca menciona $b$ ni Definición 1. Prop. 4 dice
literalmente "sea $F$ el mapa acoplado de §2.2... de clase $C^1$" y opera sólo con
$J:=\partial F/\partial p$ — cualquier $F$ vale, aditivo o de relajación. Prop. 8 define
su propia capa rápida $x_P^{t+1}=a_0x_E^t+\theta_P$ (sin término $+x_P^t$): es un
objeto aparte, no una instancia literal de la fórmula de Definición 1 con $b$
sustituido. La reclamación previa de este mismo archivo ("Qué NO toca esto") se
sostiene.

**Denoiser de difusión — confirmado, sobre el valor estático de $b$.** El párrafo
(líneas 1486–1506) construye la identidad de Tweedie sustituyendo $b$ de Definición 1
con $C_\pm=\pm1$, $V_\pm=\pm1$, $T=t$; en ningún punto usa $p_{t+1}$ ni la dinámica
iterada. Confirmado directamente contra el texto, no de fe.

**§2.2 auto-destilación — el álgebra funciona, pero con una reinterpretación, no una
sustitución directa.** Fijando $\lambda'=\eta$, $p'_t:=b_t$ y el $\eta$ del término
aditivo extra en $0$, la fórmula de §2.2 colapsa exactamente a la de relajación. Pero
$p'_t$ en §2.2 es conceptualmente una copia EMA **lenta** de $p$ (el "teacher"), no la
salida instantánea de atención — identificarlos es una reinterpretación legítima (ya
señalada con honestidad en `network-science-combinatorial-bridge.md`, "Reencuadre
final": "una reinterpretación natural... no una importación"), no una coincidencia
algebraica automática. Si Definición 1 cambia a la forma de relajación, §2.2 necesita
una nota explícita de reconciliación para que el lector no vea dos mecanismos de
"relajación" flotando sin relación declarada entre ellos — trabajo de prosa, no de
matemática nueva.

### Veredicto

Reescribir Definición 1 entera a la forma de relajación **no es limpiamente mecánico**
(no es sólo (a)+(b)), pero tampoco es una apuesta arriesgada sin red: es
**mayormente ya hecho**. De los 5 pasajes categoría (c), 4 ya tienen su matemática de
reemplazo verificada en Coq esta sesión (`RelaxationContraction.v`,
`RelaxationGlobalContraction.v`, reusando `AttentionNonExpansive.v` para la Lipschitz global de los campos); sólo
falta trasladarlos a prosa y, en el caso de la estabilidad rápida/la Lipschitz global de los campos/la acotación casi segura, escribir con cuidado el
alcance real (N=2, $2T>|V_+-V_-|$ estricto — **no** general). El único pasaje (c) sin
matemática ya lista es #7 (§4.5.1, "sigue abierto"), y es descriptivo, no una
demostración por rehacer.

Dicho esto, el veredicto no es "adelante sin reservas": el riesgo real de la reescritura
completa no está en los pasajes ya auditados, sino en dos cosas que este audit
**no** cubrió porque no se pidieron — (i) el alcance de la Opción C es estrictamente
$N=2$/afín-centrado, mientras que Definición 1 es la definición general para $R$
regiones cualesquiera; reescribir la definición general basándose en una prueba de
caso particular exige, como mínimo, dejar clarísimo en el propio enunciado que la
condición $2T>|V_+-V_-|$ (o su análogo general no probado) es una **hipótesis**, no
una consecuencia de la nueva forma — de lo contrario el paper pasaría de "abierta" a
"falsamente cerrada", un error peor que el que corrige; (ii) el plan de
`FAST_SLOW_THRESHOLD_FINDINGS_INTEGRATION_PLAN.md` ya resuelve la estabilidad rápida para $N$ **general** por una vía
distinta (Brouwer + Opial, sin requerir centrado ni Banach), y esa vía es estrictamente
más fuerte en generalidad aunque más débil en explicitud (condicional a $T$ grande, sin
constante de contracción exacta). Reescribir Definición 1 alrededor de la vía Banach/N=2
de esta sesión, cuando ya existe en el propio proyecto una vía que cubre más terreno,
sería anclar la definición canónica del paper al resultado más estrecho de los dos
disponibles.

**Recomendación**: la ruta segura ya recomendada (§4.5.7bis, subsección paralela) sigue
siendo la más prudente — no porque la reescritura sea matemáticamente insegura (no lo
es, la auditoría no encontró ninguna dependencia oculta que la Opción C rompa), sino
porque (a) el alcance probado (N=2, Banach) es más angosto que el alcance que
Prioridad 2 ya tiene planeado (N general, Brouwer+Opial), y anclar Definición 1 al más
angosto de los dos sería prematuro; (b) la definición central del paper es citada desde
~15 puntos distintos (tabla arriba) y una reescritura completa obliga a tocar los 5
pasajes (c) simultáneamente para no dejar el documento inconsistente a mitad de camino,
mientras que una subsección paralela puede aterrizar hoy sin tocar ninguno de ellos. Si
en el futuro se decide unificar N=2 (Banach) y N general (Brouwer+Opial) en un solo
resultado, ese es el momento natural para revisar si Definición 1 misma debería
cambiar — no antes.

## 2026-07-26 (nota cruzada) — la generalización N=3 de esta sección conecta con un
hallazgo positivo de diagonal cero en `gamma-lambda-zero-diagonal-criterion.md`

**Referencia, no re-derivación**: la sección de arriba ("¿la inestabilidad N=2 generaliza
a N general?") usa el mismo sub-caso tratable ($p$ escalar, $b(p)=\sum_iw_i(p)V_i$,
$w_i(p)=e^{pC_i/T}/Z(p)$, $N(p)=p$) y encuentra, para $C=(1,1,-2),V=(1,-2,1),T=1$, que
$db/dp(0)=-1$ (negativo, el primer cambio de signo de la investigación, punto fijo
localmente **estable**). `sources/gamma-lambda-zero-diagonal-criterion.md` (sección
"2026-07-26 — pregunta más angosta primero", añadida en paralelo) hace la pregunta
contigua con el mismo sub-caso: no sólo negativo, sino **exactamente cero**. Encuentra
que sí existe, y por una razón estructural limpia (simetría par en $p$, no una
coincidencia numérica): claves $(C,-C,0)$ con valores emparejados $(V,V,-2V)$ para
cualquier $C\neq0,V\neq0,T>0$ dan $b(p)$ una función par de $p$, forzando $b'(0)=0$
automáticamente. Instancia racional concreta $C=(1,-1,0),V=(1,1,-2),T=1$, Coq-verificada
en `coq/theories/ZeroDiagonalAttentionInstance.v` (compila limpio, 0 admits). Consecuencia:
$F'(0)=1+\eta\cdot0=1$ exactamente para todo $\eta$ — un punto fijo **marginal**, sobre la
frontera $\rho(J)=1$ ("filo") que Corolario 1/Proposición 4 ya nombran, distinto tanto del
caso $N=2$ centrado (siempre inestable, $F'(0)>1$) como de este contraejemplo $N=3$
(estable, $F'(0)=1-\eta$). Los tres casos juntos ($N=2$: $J_{pp}>0$ siempre;
este archivo, $N=3$: $J_{pp}<0$ posible; `gamma-lambda-zero-diagonal-criterion.md`, $N=3$:
$J_{pp}=0$ posible) muestran que el signo/anulación de $J_{pp}=\mathrm{Cov}_w(C,V)/T$ en el
punto fijo centrado es una cantidad genuinamente libre para $N\ge3$, cubriendo los tres
regímenes por construcción, no sólo dos de tres. No se tocó `manuscript/paper.md`.
