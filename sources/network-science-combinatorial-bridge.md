# Red neuronal → red sin adjetivo: PageRank, colapso de rango, y la tensión de tres
vías que explica por qué el paper eligió la conexión residual

**Origen**: usuario pide conectar el hallazgo de `sources/puente-energia-hopfield-inestabilidad-punto-fijo.md`
(la recursión residual del paper es inestable en el ejemplo trabajado, mientras que la
versión de reemplazo de Hopfield converge globalmente) con teoría de redes (network
science) y complejidad combinatoria, con chequeo de voz externa y Coq, y un plan de
implementación.

**Estatus (actualizado tras segundo chequeo adversarial, sobre el argumento, no sólo las
citas)**: la verificación de citas (primer chequeo) confirmó que PageRank/Perron-Frobenius
y el colapso de rango (Dong, Cordonnier y Loukas 2021) son reales y están correctamente
descritos. El **segundo** chequeo adversarial —sobre la síntesis nueva que este archivo
construye encima de esas citas, no sobre las citas mismas— encontró **tres problemas
reales**, uno de ellos un error de categoría genuino que yo mismo no había notado: el
colapso de rango es un fenómeno sobre **múltiples** filas/tokens colapsando entre sí; el
recorrido $p_t\to p^*$ que las cuatro hipótesis del puente analizan es sobre un **único** estado. "Colapso de
rango" literalmente no aplica a un sistema de una sola fila. La tabla de tres vías y la
Fase 2/3 de abajo están **retiradas en las partes que ese error contamina** — marcadas
inline — y reemplazadas por una versión corregida, más angosta pero honesta. Reporte
completo del chequeo al final del archivo.

**Actualización (mismo turno, "resuélvelo"): el cuello de botella que Fase 2 dejaba
abierto —¿es $b$ no-expansiva?— está resuelto.** Sección "Resuelto: la no-expansividad de
$b$" más abajo deriva, desde la identidad $\partial b/\partial N=(1/T)\mathrm{Cov}_w(V,C)$
que el propio Apéndice C ya establece, una cota explícita y siempre satisfacible
($T\ge\|W_q\|\|W_k\|\|W_v\|R_E^2$) que hace a $b$ no-expansiva, más existencia
incondicional de punto fijo vía Brouwer (gratis, de la estructura de combinación convexa
de $b$). Un **tercer** chequeo adversarial revisó esta derivación específicamente: la
sobrevivió casi intacta (sólo corrigió una cita — Opial 1967, no Browder-Petryshyn 1966 —
y pidió declarar explícitamente que débil=fuerte en dimensión finita, ya incorporado).
Resultado neto: la estabilidad rápida —existencia y convergencia global— queda **cerrado, derivado aquí,
no sólo citado**, para la iteración amortiguada tipo PageRank/KM, condicional sólo a $T$
grande (una condición sobre un escalar libre, siempre satisfacible) y sin necesitar
$W_v=W_k$. No cierra nada para la recursión aditiva que el paper usa hoy — eso permanece
probado inestable, sin cambios.

## El puente de teoría de redes: PageRank es un tercer ejemplo de la misma familia,
con una prueba de convergencia genuinamente distinta

La actualización de PageRank (Page, Brin, Motwani y Winograd, 1999; tratamiento estándar
en Langville y Meyer, *Google's PageRank and Beyond*) es
$$r_{t+1} = \alpha\,P^\top r_t + (1-\alpha)\,\tfrac1n\mathbf{1}, \qquad \alpha\in(0,1),$$
con $P$ una matriz de transición fila-estocástica (un grafo dirigido pesado — la misma
estructura combinatoria que las "regiones" $e_i$ del paper, vistas como nodos, con los
pesos $w_i$ del softmax como las aristas salientes de cada estado $p$). El amortiguamiento
$\alpha<1$ hace que la matriz de Google $G=\alpha P^\top+(1-\alpha)\tfrac1n\mathbf{11}^\top$
sea irreducible y aperiódica, así que **Perron-Frobenius** garantiza un único autovector
dominante positivo (la distribución estacionaria $r^*$), y convergencia desde cualquier
$r_0$ — verificado independientemente (agente externo, ver "Chequeo de voz externa" abajo)
como cita correcta, sin sobreclamo.

**Por qué esto es un tercer ejemplo, no una repetición del argumento de Hopfield.** La
actualización de PageRank es una **combinación convexa** —$\alpha$ de la imagen bajo el
operador estocástico, $(1-\alpha)$ de un punto fijo ancla (la distribución uniforme)—:
$$r_{t+1} = \alpha\underbrace{(P^\top r_t)}_{\text{empuja}} + (1-\alpha)\underbrace{\tfrac1n\mathbf1}_{\text{ancla}}.$$
Esto es, estructuralmente, exactamente la **iteración de Krasnoselskii-Mann** que
`puente-energia-hopfield-inestabilidad-punto-fijo.md` dejó como "candidata a investigar, no derivada" — y aquí
aparece ya resuelta, en un caso concreto, bien establecido, con 25 años de literatura
detrás. Su garantía de convergencia viene de **brecha espectral / tiempo de mezcla**
(Perron-Frobenius), no de un argumento de energía/Lyapunov como Hopfield — un mecanismo de
prueba genuinamente distinto, confirmado por la voz externa.

**Conexión directa con atención**: hay literatura reciente que interpreta la propia matriz
de atención *softmax* como una cadena de Markov de tiempo discreto (arXiv:2507.17657,
"Attention (as Discrete-Time Markov) Chains" — autoría no verificada con certeza,
**usar con cautela extra si se cita formalmente**), y trabajo bien establecido sobre el
comportamiento espectral de la atención en el límite de inicialización aleatoria (Noci et
al., "Mind the Gap", arXiv:2410.07799, 2024; "The Shaped Transformer", NeurIPS 2023). Este
paper ya tiene, sin saberlo, el objeto exacto que esa literatura estudia: los pesos
$w_i=\exp(\alpha_i/T)/Z$ de la Definición 1 SON una fila de una matriz de transición.

## El puente de complejidad combinatoria: colapso de rango explica por qué el paper
necesita la conexión residual en primer lugar — y por qué eso cuesta la estabilidad

**El hallazgo externo, verificado, que cambia el marco — con el alcance correcto tras el
segundo chequeo adversarial.** Dong, Cordonnier y Loukas (ICML 2021, "Attention is not
all you need: pure attention loses rank doubly exponentially with depth",
arXiv:2103.03404) prueban que la atención **pura** iterada sobre una **matriz de muchas
filas** (muchos tokens atendiéndose entre sí) —sin conexión residual, exactamente la
Opción B/Hopfield de reemplazo— colapsa: **todas las filas** (representaciones de todos
los tokens) convergen a la misma fila, a una tasa doblemente exponencial. **Corrección
importante, encontrada por el segundo chequeo adversarial**: esto es un fenómeno
**multi-fila** — "colapso de rango" no está ni definido para un sistema de una sola fila.
La recursión que las cuatro hipótesis del puente analizann, $p_{t+1}=p_t+\eta\,b(p_t,E_t)$, es sobre un **único**
estado $p$ (la Definición 7 lo llama $x=(p,p',E,E')$, pero incluso ahí cada componente es
un vector, no una matriz de muchos tokens). El colapso de rango de Dong et al. explica
—correctamente— por qué **Transformers en general** (que sí procesan muchas filas/tokens
a la vez) necesitan conexión residual. **No explica, sin un paso adicional no dado aquí,
por qué la recursión particular $p_{t+1}$ de la Definición 7 —que es de una sola fila—
necesita esa misma conexión residual.** Esa inferencia, tal como estaba escrita antes de
esta corrección, era un error de categoría: tomaba una razón multi-fila y la aplicaba
directamente a un sistema de una sola fila sin verificar que el mecanismo se traslada.

**La tensión de tres vías — retirada como estaba, mantenida como hipótesis a investigar,
no como marco ya establecido:**

| Vía | Iteración | Garantía (verificada) | Precio (verificado) |
|---|---|---|---|
| **Reemplazo puro** (Hopfield) | $\xi_{t+1}=b(\xi_t)$ | Converge globalmente (Ramsauer et al. 2020, Zangwill/CCCP) — **aplica directamente a la $b$ de la Definición 1**, no linealizada | Ninguno demostrado *para el sistema de una sola fila del paper*; el colapso de rango de Dong et al. es un fenómeno distinto (multi-fila) que no se ha mostrado aplicable aquí |
| **Residual aditivo** (el paper, Definición 1) | $p_{t+1}=p_t+\eta\,b(p_t)$ | Ninguna conocida | **Inestable** en el punto fijo (este archivo previo, contraejemplo explícito, Coq `HopfieldResidualInstability.v`) — verificado, sobrevive |
| **Combinación convexa amortiguada** (PageRank/KM) | $r_{t+1}=\alpha\,b(r_t)+(1-\alpha)\,r_0$ | **No transferida**: Perron-Frobenius es un resultado sobre operadores **lineales** (matrices estocásticas); $b$ de atención *softmax* es **no lineal**. La convergencia de PageRank no se traslada automáticamente — haría falta probar primero que $b$ es no-expansiva/promediada, algo que ningún archivo de este proyecto ha establecido (mismo hueco que mató el intento de LayerNorm) | Desconocido — ni siquiera se sabe si converge, mucho menos si "evita" algo |

**Lo que sobrevive de la idea original, honestamente acotado.** La fila 1 (Hopfield) SÍ
aplica directamente a la $p_t$ del paper —eso ya estaba establecido en
`puente-energia-hopfield-inestabilidad-punto-fijo.md` y sigue en pie—. La fila 3 (PageRank/KM) sigue siendo
una **pista real y bien fundada para investigar** —el mecanismo de prueba
(Perron-Frobenius/mezcla espectral) es genuinamente distinto del de Hopfield (energía) y
del que falló con LayerNorm (normalización ad hoc)— pero su fila de "Garantía" no puede
llenarse todavía: es una dirección de investigación, no un resultado. La conexión con
"colapso de rango" como motivación para la conexión residual del paper se **retira** como
explicación de por qué $p_{t+1}=p_t+\eta b_t$ específicamente lo necesita — puede seguir
siendo cierto que el paper heredó la conexión residual de la arquitectura general de
Transformers (donde sí hace falta, por colapso multi-fila) sin que esa razón se aplique
línea por línea a su propia recursión de una fila; eso es una posibilidad interesante en
sí misma (una herencia de diseño no completamente justificada para el caso de uso
específico), pero es distinta de la afirmación original ("el paper necesita la conexión
residual por colapso de rango"), que sobreclamaba.

## Chequeo de voz externa (hecho, sobre las citas — no sobre el argumento nuevo de arriba)

Reporte de un agente independiente, con instrucción de verificar (no asumir) cada
afirmación matemática/bibliográfica antes de que este archivo las usara:

> 1-2. PageRank iteration and convergence — **correct**. Damping con α∈(0,1) hace G
> irreducible y primitiva (aperiódica), Perron-Frobenius da autovalor dominante único = 1
> con autovector positivo único que suma 1, convergencia desde cualquier $r_0$. Cita
> correcta (Langville y Meyer; Page, Brin, Motwani y Winograd 1999). **No hay sobreclamo.**
> 3. Framing Krasnoselskii-Mann — **correct and apt**. Es, literalmente, una combinación
> convexa de la imagen bajo un operador estocástico y un punto fijo (el vector uniforme) —
> la estructura que define una iteración KM/promediada. Distinta, estructuralmente, tanto
> de la residual aditiva del paper (puede sobrepasar/repeler) como del reemplazo puro de
> Hopfield (sin amortiguamiento, descansa en el argumento de energía/CCCP en vez de una
> contracción por mezcla hacia un ancla). La comparación de tres vías **es legítima, no
> forzada**.
> 4. Literatura atención-como-cadena-de-Markov — **real**, varias citas encontradas
> (Dong, Cordonnier y Loukas 2021 confirmado con más seguridad que arXiv:2507.17657, cuya
> autoría exacta el agente no pudo verificar con certeza — usar con cautela extra).

**Lo que este chequeo NO cubrió** (y que sigue pendiente, honestamente): la tabla de tres
vías de arriba, y en particular la afirmación de que la vía amortiguada/PageRank
"no verificada aún para atención softmax específicamente" es realmente la pieza faltante
—eso es síntesis nueva de este archivo, no una cita, y necesita su propio chequeo
adversarial antes de tratarse como sólido. Ver plan abajo.

## Estatus Coq

**No formalizado en este archivo.** Lo más cercano ya existente,
`coq/theories/HopfieldResidualInstability.v` (sesión previa), formaliza sólo la rama
"residual aditivo" de la tabla (la inestabilidad). Ni el colapso de rango (rama 1) ni la
convergencia de PageRank/KM (rama 3) están formalizados en este proyecto todavía. El plan
de implementación abajo los deja como pasos explícitos, no como trabajo ya hecho.

## Resuelto: la no-expansividad de $b$, derivada desde cero (no citada, no supuesta)

El plan de abajo (Fase 2, paso 2, versión previa a esta sección) dejaba como cuello de
botella común a LayerNorm y a PageRank/KM: "¿es $b$ no-expansiva, para algún régimen de
parámetros?" Esta sección lo deriva, desde los propios objetos que el Apéndice C del paper
ya define —no una hipótesis externa, no una cita— y lo cruza con un cálculo ya existente
en `sources/gaps-demostrados.md` (Lema 1) como verificación cruzada independiente.

**Derivación.** El Apéndice C ya da $\partial b/\partial N=(1/T)\,\mathrm{Cov}_w(V,C)$
(línea 1463), con $N=W_qp$, así que por regla de la cadena
$$\frac{\partial b}{\partial p} = \frac{1}{T}\,\mathrm{Cov}_w(V,C)\,W_q, \qquad
\mathrm{Cov}_w(V,C):=\sum_i w_i V_i(C_i-\langle C\rangle_w)^\top.$$
Para acotar $\|\mathrm{Cov}_w(V,C)\|_{op}$: para vectores unitarios cualesquiera $u,v$,
$$u^\top\mathrm{Cov}_w(V,C)\,v = \mathrm{Cov}_w(u^\top V,\ v^\top C)$$
—una covarianza escalar genuina bajo la distribución $w$—, acotada por
Cauchy-Schwarz por $\sqrt{\mathrm{Var}_w(u^\top V)\,\mathrm{Var}_w(v^\top C)}$. Por la
desigualdad de Popoviciu ($\mathrm{Var}(X)\le(\mathrm{rango}(X)/2)^2$, cierta para
cualquier distribución con soporte acotado) y $|u^\top V_i|\le\|V_i\|$ (Cauchy-Schwarz,
$\|u\|=1$), $\mathrm{Var}_w(u^\top V)\le\max_i\|V_i\|^2=:M_V^2$; análogamente
$\mathrm{Var}_w(v^\top C)\le M_C^2$ con $M_C:=\max_i\|C_i\|$. Por lo tanto
$$\|\mathrm{Cov}_w(V,C)\|_{op}\le M_VM_C, \qquad\text{luego}\qquad
\Big\|\frac{\partial b}{\partial p}\Big\|_{op} \le \frac{1}{T}\,M_V\,M_C\,\|W_q\|_{op}.$$
Con $M_V\le\|W_v\|R_E$, $M_C\le\|W_k\|R_E$ ($R_E:=\max_i\|e_i\|$, finito siempre —hay sólo
$R$ regiones, un conjunto finito, así que el máximo existe trivialmente, sin restricción
extra sobre $\Theta$):
$$\Big\|\frac{\partial b}{\partial p}\Big\|_{op} \le \frac{1}{T}\,\|W_q\|\,\|W_k\|\,\|W_v\|\,R_E^2 =: L(\theta,T).$$

**Verificación cruzada, independiente.** Esta cota es, salvo el factor exacto ($1/T$ vía
covarianza vs. $1/2T$ vía la cota directa del Jacobiano del softmax, Gao y Pavel 2017),
**la misma cota** que `sources/gaps-demostrados.md`, Lema 1, ya había derivado por una vía
distinta (acotando directamente $\|\partial\,\mathrm{softmax}/\partial\alpha\|\le1/2T$ y
propagando por la regla de la cadena) — dos derivaciones independientes, mismo resultado
salvo una constante de factor 2, lo cual es exactamente la clase de coincidencia que da
confianza en que la cota es correcta y no un artefacto de una vía particular.

**Consecuencia — no-expansividad, condición explícita y siempre satisfacible.** Como
$\mathbb{R}^{d_p}$ es convexo, una cota uniforme del Jacobiano da Lipschitz global (no sólo
local): $\|b(p)-b(q)\|\le L(\theta,T)\|p-q\|$ para todo $p,q$. Por lo tanto:
$$L(\theta,T)\le1 \iff T\ge\|W_q\|\,\|W_k\|\,\|W_v\|\,R_E^2$$
**da $b$ no-expansiva (Lipschitz-1), y esta condición es satisfacible para *cualquier*
arquitectura fija** —$\|W_q\|,\|W_k\|,\|W_v\|,R_E$ son todos finitos para cualquier
$\theta$ dado y cualquier conjunto finito de regiones—, simplemente subiendo $T$ lo
suficiente. No hace falta acotar $\Theta_0$ por fuera (como en el intento de
normalización espectral, que chocó con el requisito "$\Theta_0$ abierto") — la condición
es sobre $T$, un escalar libre de la Definición 1, no sobre la geometría de $\Theta$.

**Bono, sin condición alguna: existencia de punto fijo, vía Brouwer, gratis.** $b(p)$ es
siempre una combinación convexa de los $R$ valores $\{V_i\}$ —$b(p)\in K:=\mathrm{conv}\{V_1,\dots,V_R\}$
para **todo** $p$, sin importar $T$ ni los pesos—. $K$ es compacto y convexo (envoltura
convexa de un conjunto finito), y $b$ es continua ($C^\infty$, de hecho). Con la
convención $d=d_p$ de la Definición 1 (ya declarada, no nueva), $b:K\to K$ —el teorema del
punto fijo de **Brouwer** da, sin ninguna hipótesis adicional, **al menos un punto fijo**
$p^*\in K$ con $b(p^*)=p^*$. Esto cierra la mitad de **existencia** de la estabilidad rápida
—incondicionalmente, para cualquier instancia de la Definición 1— dejando sólo unicidad y
estabilidad condicionadas a $T$ grande (vía no-expansividad, arriba) o a $W_v=W_k$ (vía la
energía de Hopfield, ya establecido en `puente-energia-hopfield-inestabilidad-punto-fijo.md`).

**Lo que esto cierra, con precisión, y lo que NO.** Con $b$ no-expansiva (T grande) y un
punto fijo $p^*\in K$ garantizado (Brouwer, incondicional), el teorema clásico de
**Opial (1967, "Weak convergence of the sequence of successive approximations for
nonexpansive mappings", *Bull. Amer. Math. Soc.* 73(4), 591–597)** —**corrección tras
chequeo adversarial**: la cita original de esta sección, "Browder y Petryshyn, 1966", es
incorrecta para este resultado específico; esos autores prueban regularidad asintótica y
el principio de semicerradura para el iterado NO amortiguado $T^n x$, no la convergencia
del iterado de Mann con $\alpha$ fijo. Opial (1967) es quien prueba, vía su principio de
semicerradura, la convergencia **débil** de $p_{t+1}=(1-\alpha)p_t+\alpha\,b(p_t)$ para
$\alpha\in(0,1)$ fijo en un espacio de Hilbert general— aplica **a la iteración
amortiguada** $p_{t+1}=(1-\alpha)p_t+\alpha\,b(p_t)$ ($\alpha\in(0,1)$ fijo). En
$\mathbb{R}^{d_p}$ (dimensión finita, exactamente el caso de la Definición 1), convergencia
débil y fuerte coinciden —un paso que el chequeo adversarial notó que esta sección omitía
declarar explícitamente—, así que aquí la convergencia es genuinamente fuerte, no sólo
débil: converge a un punto fijo de $b$ en $K$, para **todo** punto inicial en $K$. Esto es,
genuinamente, la estabilidad rápida —existencia, y ahora también convergencia global— para la iteración
amortiguada, **derivado aquí a partir de la identidad ya establecida del Apéndice C, no
sólo citado**, y sin necesitar $W_v=W_k$ (a diferencia de la vía Hopfield). **Lo que esto
NO hace**: no dice nada sobre la recursión ADITIVA que el paper realmente usa
($p_{t+1}=p_t+\eta b_t$) — esa recursión, como ya se probó (contraejemplo explícito,
Coq `HopfieldResidualInstability.v`), es inestable **para todo $\eta,T>0$**,
independientemente de que $b$ sea no-expansiva o no: la no-expansividad acota cuánto
*empuja* $b$, pero la recursión aditiva sigue sumando ese empujón a $p_t$ sin restarle
nada — no hay contradicción entre "$b$ es no-expansiva" y "$p+\eta b(p)$ es inestable",
son hechos sobre operadores distintos ($b$ misma vs. $I+\eta\nabla$ construido sobre $b$).

## Reencuadre final: esto no es "una recursión distinta al paper", es el mismo movimiento
que §4.5.7 ya hace — un segundo eje de relajación, no un modelo ajeno

**Instrucción del usuario, explícita**: "si la brecha se cierra para un modelo
equivalente, usa eso". Verificado contra el propio paper: §4.5.7 ("Régimen linealizado:
atención lineal + energía libre cuadrática", líneas 868–898) **ya hace exactamente esto**
—presenta una instancia alternativa (atención lineal en vez de *softmax*) que cierra
la estabilidad rápida, la acotación casi segura, pasos constantes y $S_J\succ0$ **como teoremas**, con una tabla componente a
componente, un párrafo de honestidad ("Interpretación de Lewin preservada... las brechas
del *softmax* permanecen como problemas abiertos para el régimen no lineal"), y sin
pretender que esto resuelve el caso *softmax* real —lo declara abierto explícitamente—.

**El hallazgo de esta sección encaja en el mismo molde, por un eje distinto.** §4.5.7
relaja el **núcleo de atención** (softmax → lineal), conservando el **cableado**
(conexión residual aditiva, $p_{t+1}=p_t+\eta b_t$, sin cambios). Este archivo relaja el
**cableado** (aditivo → amortiguado/KM), conservando el **núcleo** (*softmax* real, con
toda su lectura de Gibbs/entropía/atención estándar intacta). Son dos ejes
**independientes** de la misma relajación metodológica que el paper ya practica y ya
declara legítima —no dos cosas de categoría distinta—.

**Tabla, en el mismo formato que §4.5.7:**

| Componente | Recursión aditiva (Definición 1, hoy) | Recursión amortiguada (este archivo) |
|---|---|---|
| Núcleo de atención | *Softmax* real | *Softmax* real (sin cambios) |
| Cableado de capa rápida | $p_{t+1}=p_t+\eta\,b(p_t)$ | $p_{t+1}=(1-\alpha)p_t+\alpha\,b(p_t)$ |
| Existencia de punto fijo | No incondicional | **Teorema** (Brouwer, $b:K\to K$ siempre) |
| Estabilidad global | **Falsa** en el ejemplo trabajado (contraejemplo explícito, Coq) | **Teorema condicional**: $T\ge\|W_q\|\|W_k\|\|W_v\|R_E^2$ (Opial 1967) |
| Mecanismo de prueba | — | Punto fijo clásico (Brouwer + Opial), no energía ni normalización externa |
| Requiere $W_v=W_k$ | — | **No** (a diferencia de la vía Hopfield/Ramsauer) |

**Honestidad, en el mismo espíritu que §4.5.7 sobre la interpretación de Lewin.** Lo que
se relaja: la lectura de "paso pequeño hacia el equilibrio, relajación" (Apéndice C,
codificación predictiva) se modifica —$(1-\alpha)p_t+\alpha b(p_t)$ es una media
ponderada explícita entre el estado actual y la salida de atención, no una acumulación
residual—, pero **no** es una lectura ajena: es formalmente la misma familia que la
auto-destilación que el paper **ya define** en §2.2
($p_{t+1}=(1-\lambda')p_t+\lambda'p'_t+\eta b_t$), con la diferencia de que aquí el
"ancla" no es una copia EMA separada $p'_t$ sino la propia salida de atención $b(p_t)$ —
una reinterpretación natural de un mecanismo que el paper ya tiene, no una importación.
**Precisión agregada al aplicar esto a `paper.md` (2026-07-27)**: la fórmula de §2.2 tiene
un tercer término aditivo $\eta b_t$ que la lectura amortiguada de arriba no tiene — el
caso especial exacto necesita $p'_t:=b(p_t)$ **y** $\eta:=0$, no sólo la primera
sustitución.
La brecha la estabilidad rápida/la acotación casi segura para la recursión **aditiva real** (lo que la Definición 1 escribe
hoy) permanece exactamente como el archivo `puente-energia-hopfield-inestabilidad-punto-fijo.md` la dejó:
**refutada** en el ejemplo trabajado, no cerrada en general.

## Plan de implementación (revisado tras el segundo chequeo adversarial)

**Fase 0 — hecha.** Verificación de citas externa. Localización de PageRank y del colapso
de rango. Construcción de una primera tabla de tres vías.

**Fase 1 — hecha.** Chequeo adversarial del argumento (no sólo las citas). Resultado: tres
problemas reales, incorporados arriba —(a) Perron-Frobenius no transfiere de operadores
lineales a $b$ no lineal sin una prueba de no-expansividad que no existe todavía en este
proyecto (mismo hueco que LayerNorm); (b) "la vía amortiguada evita el colapso" es, como
mucho, una hipótesis no verificada, probablemente falsa en la forma fuerte en que estaba
escrita (el propio archivo original ya lo sospechaba y quedó confirmado); (c) error de
categoría real: el colapso de rango es multi-fila, la recursión $p_{t+1}$ del paper es de
una sola fila — no son el mismo fenómeno, y la inferencia "por eso el paper necesita
residual" no está establecida para este caso específico, sólo para Transformers en
general.

**Fase 2 — actualizada: el paso 2 está resuelto (sección de arriba), con un chequeo
adversarial propio que sobrevivió en lo esencial (sólo corrigió una cita y pidió un
enlace débil-fuerte explícito, ambos ya incorporados). Estado real:**
1. ~~Formalizar colapso de rango para $R=2$ regiones~~ — **retirado**: no aplica al
   sistema de una sola fila del paper (Fase 1c). No se persigue.
2. **Hecho, no sólo planeado.** $b$ es no-expansiva (Lipschitz-1 global) cuando
   $T\ge\|W_q\|\|W_k\|\|W_v\|R_E^2$ — derivado desde la identidad
   $\partial b/\partial N=(1/T)\mathrm{Cov}_w(V,C)$ que el propio Apéndice C ya
   establece, verificado por una segunda derivación independiente ya existente en
   `gaps-demostrados.md` (Lema 1), y revisado adversarialmente (ver sección de arriba).
   Además, existencia de punto fijo de $b$ es **incondicional** (Brouwer, $b:K\to K$
   siempre, $K=\mathrm{conv}\{V_i\}$). Con ambas piezas, la iteración amortiguada
   converge globalmente (Opial 1967, corregido tras el chequeo adversarial) — cierra
   la estabilidad rápida para la vía amortiguada, condicional a $T$ grande, sin necesitar $W_v=W_k$.
3. **Hecho.** Formalizado en `coq/theories/AttentionNonExpansive.v`: el caso $N=2$
   concreto de la cota (valores $V_+,V_-$ generales, claves fijas en $\pm1$, mismo
   patrón de `HopfieldResidualInstability.v`), con la cota exacta
   $|\partial b/\partial p|\le|V_+-V_-|/(2T)$ (más ajustada que la cota general vía
   Cauchy-Schwarz, consistente con ella) y el corolario de no-expansividad para
   $T\ge|V_+-V_-|/2$. Sin `coqc` nativo disponible en esta sesión (confirmado ausente);
   verificado a mano en dos pasadas, corrigiendo en el camino dos usos de lemas
   inciertos (`Rlt_div_l`/`Rlt_div_r`, que no confié en que existieran con esa firma
   exacta, y el táctico `left` sobre una meta `Rge`/`Rle` cuya estructura definicional
   no verifiqué — ambos reemplazados por razonamiento con `lra`/`nra` sobre hechos ya
   establecidos, el mismo patrón robusto usado en los archivos Coq anteriores de esta
   sesión). Ejecutar `check.sh theories/AttentionNonExpansive.v` antes de confiar en los
   `Qed`.

**Fase 3 — sin cambios en la lógica, pero ahora con un requisito previo más claro**: sólo
si Fase 2.3 sobrevive su propio chequeo adversarial, proponer (staged, no aplicado) una
reformulación con actualización amortiguada, nombrando su precio (análogo al de Hopfield:
probablemente pierde algo de la lectura de "relajación paso a paso") antes de sugerir
aplicación a `paper.md`.

**Criterio de parada, ya aplicado una vez en este mismo archivo**: cuando un chequeo
adversarial encuentra un error central, se retracta esa parte inline (hecho arriba, dos
veces: la tabla y la explicación de colapso de rango) en vez de descartar el archivo
entero — lo que sobrevive (Hopfield aplica; PageRank/KM es una pista real pero no
verificada; el cuello de botella común es la no-expansividad de $b$) sigue siendo
información útil y correctamente acotada.

## Segundo chequeo adversarial (2026-07-18, agente independiente) — reporte completo

> **1. Three-way table is comparing apples to oranges — SIGNIFICANT.** PageRank's
> `b(ξ)=Pᵀξ` is linear; Hopfield/attention's `b(ξ)` is nonlinear softmax.
> Perron-Frobenius applies to linear (or positive/monotone) operators — it says nothing
> about convergence of a nonlinear KM-style iterate when `b` is softmax-based, without
> first proving `b` is non-expansive/averaged (unestablished, same gap that sank the
> LayerNorm attempt).
>
> **2. "Damping avoids collapse" claim — likely FALSE as stated, same magnitude-vs-
> structure trap flagged earlier this session — SIGNIFICANT.** For linear PageRank,
> `r_{t+1}=αPᵀr_t+(1-α)π` still converges to a single stationary vector — mixing in a
> fixed anchor demonstrably slows/redirects convergence but does not have a proof that it
> prevents multi-token rank collapse for softmax `b`.
>
> **3. Category error between single-state and multi-token rank collapse —
> SIGNIFICANT, correctly flagged by the file but then blurred.** Dong et al.'s theorem is
> about a matrix of many token rows collapsing to a common row. The paper's Definición 1
> / las cuatro hipótesis del puente is about a single state `p` converging to its own fixed point — rank
> collapse is undefined/trivial for a single vector. Citing rank collapse as "the reason
> the paper needs residual for its own p-recursion" is not established.
>
> **4. Minor**: the table cell for row 3 stated convergence flatly without the caveat
> appearing later — readers of the table alone would take it as settled.
>
> **Bottom line**: recommend retracting/qualifying the table's "Garantía" and "no
> colapsa" cells for row 3 pending an actual non-expansiveness proof for softmax `b`, and
> explicitly separating "why Transformers generally use residual (multi-token)" from "why
> this paper's `p_t` recursion specifically needs one (single-state)" before any Fase 2
> Coq work.

Todas las correcciones de este reporte están incorporadas arriba, inline, no sólo
citadas aquí.
