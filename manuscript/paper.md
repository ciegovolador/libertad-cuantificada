---
title: "La libertad como acoplamiento: teoría de campo, juego y una medida operativa de la libertad"
author: "Proyecto libertad"
date: "3 de julio de 2026"
lang: es
---

## Resumen

La teoría de campo de Kurt Lewin sostiene que la conducta es función conjunta de la
persona y su entorno, $B = f(P, E)$, pero deja sus nociones centrales sin forma
matemática. Este trabajo se la da, y de ella extrae una definición medible de
libertad. Primero mostramos que el campo lewiniano, formalizado mínimamente, es
exactamente un mecanismo de atención: la conducta resulta ser
$\operatorname{softmax}(QK^{\top}/\sqrt d)\,V$ (Proposición 1). Segundo, cuando el
entorno responde al esfuerzo de la persona, la dinámica queda gobernada por el
acoplamiento $\gamma = u'(v)$ entre esfuerzo y reacción, y definimos la **libertad**
como el margen $1-\gamma$: una cantidad que no puede conocerse por introspección,
sólo midiéndola —perturbando la propia conducta y observando la respuesta del campo
(Proposición 2)—. Los autómatas celulares dan un modelo concreto donde la definición
corre y sus regímenes se ven. El resto del aparato —la vida como secuencia, el juego
que se juega para seguir jugando, la segunda libertad, la de continuación— se
desarrolla en el texto.

---

## 1. Introducción

¿Puede definirse la libertad con precisión, y no sólo invocarse? La palabra suele
usarse como ausencia de obstáculos: soy libre si nada me lo impide. Esa lectura es
estática y engañosa, porque hay situaciones sin ningún muro visible en las que todo
esfuerzo se cancela igual, y situaciones que se *sienten* sin salida y sin embargo
ceden.

La tesis de este trabajo es que la libertad se deja medir cuando se la piensa dentro
de un campo lewiniano hecho dinámico, y que lo que la decide no es la distancia ni la
presencia de barreras, sino **cómo responde el entorno cuando uno empuja**. Esa
respuesta se resume en un número, el acoplamiento $\gamma$, y la libertad resulta ser
$1-\gamma$. El argumento se construye por capas: de dónde sale la conducta ($(V\cdot
N)/C$ y la atención, §2); que la persona y el entorno son **dos jugadores** (§3); que
la vida es una **secuencia** cuyo fin es seguir jugando (§4); qué pasa cuando la meta
se mueve (persecución y $\gamma$, §5); la definición de la libertad-de-meta y sus
consecuencias (§6); la segunda libertad —la identidad y su continuación— (§7); y un
modelo concreto donde todo esto se ve correr, los autómatas celulares (§8). El §9
delimita el alcance.

Un apunte de registro: los resultados formales (Proposiciones 1–4) son puentes
deliberadamente modestos —vuelven exacta una correspondencia, fijan un umbral o un criterio
de estabilidad local—; el peso del trabajo es **conceptual**, y su validación última es que
la definición operativa de §6 corre en un modelo concreto (§8).

## 2. Del deseo a la conducta: $(V\cdot N)/C$ y la forma de atención

En su forma de origen, la libertad de un agente es su **subjetividad** dividida por
sus **condiciones**. La subjetividad es lo que las cosas valen para él según lo que
necesita —valores por necesidades, $S = V\cdot N$— de modo que

$$\text{libertad de origen} \;=\; \frac{S}{C} \;=\; \frac{V \cdot N}{C}.$$

Esta cantidad no es todavía la libertad de §6: es lo que, formalizada, produce la
**conducta**. Para verlo, recordemos el vocabulario de Lewin. El **espacio vital**
es la totalidad de la persona y su entorno tal como existen para ella ahora. El
principio de **contemporaneidad** afirma que la conducta presente depende sólo del
campo presente. Una **valencia** es el signo y la fuerza con que una región atrae o
repele; una **tensión**, un estado de necesidad que busca resolverse; una
**barrera**, una región que bloquea el paso; la **locomoción**, el desplazamiento por
el espacio vital.

Damos a cada término una forma mínima.

> **Definición 1 (campo).** Un **campo** es una tupla
> $(p, \{e_i\}_{i=1}^{R}, W_q, W_k, W_v)$, donde $p \in \mathbb{R}^{d_p}$ es el estado
> de la persona, $e_1,\dots,e_R \in \mathbb{R}^{d_e}$ son las regiones del entorno, y
> $W_q \in \mathbb{R}^{d\times d_p}$, $W_k, W_v \in \mathbb{R}^{d\times d_e}$ son
> matrices de lectura. La **necesidad** es $N := W_q\,p \in \mathbb{R}^d$ (lo que la
> persona consulta); las **condiciones** son $C_i := W_k\,e_i \in \mathbb{R}^d$ (las
> claves del entorno); los **valores** son $V_i := W_v\,e_i \in \mathbb{R}^d$ (su
> contenido). Las tres lecturas comparten la dimensión $d$, de modo que la afinidad
> $\langle N, C_i\rangle$ está bien definida. La **valencia** de la región $i$ es la afinidad
> $$\alpha_i := \langle N, C_i\rangle = (W_q\,p)^{\top}(W_k\,e_i),$$
> los **pesos** son $w_i := \exp(\alpha_i/\sqrt d)/Z$ con
> $Z := \sum_{j=1}^{R} \exp(\alpha_j/\sqrt d)$, y la **conducta** y su efecto sobre el
> estado son
> $$b := \sum_{i=1}^{R} w_i\,V_i, \qquad p_{t+1} = p_t + \eta\, b_t, \quad \eta > 0.$$

Cada pieza realiza un término de Lewin. La valencia es una forma bilineal —el mismo
entorno con distinta persona da un campo distinto—. Los pesos imponen la
contemporaneidad: sólo ponderan lo presente, normalizados por las condiciones que
compiten. Una **tensión** es la distancia al estado-meta $p^\star$; una **barrera**,
una región cuyo peso $w_i$ se anula; la **locomoción** es el efecto acumulado de $b$
sobre el estado.

> **Definición 2 (convenciones del eslogan).** El eslogan $(V\cdot N)/C$ **no introduce
> objetos nuevos**: renombra, en el vocabulario del deseo, la misma conducta $b$ de la
> Definición 1. En él, el producto $V\cdot N$ denota la **agregación de los valores pesada
> por la afinidad necesidad–condición**,
> $$S := \sum_{i=1}^{R} \exp\big(\langle N, C_i\rangle/\sqrt d\big)\,V_i,$$
> y la división $/C$ denota la **normalización por la partición de esas mismas
> condiciones**, $Z(C) = \sum_{j=1}^{R} \exp\big(\langle N, C_j\rangle/\sqrt d\big)$.

> **Proposición 1 (la conducta es atención).** Con las Definiciones 1 y 2,
> $$\frac{V\cdot N}{C} \;=\; \frac{S}{Z} \;=\; b \;=\;
> \operatorname{softmax}\!\big(QK^{\top}/\sqrt d\big)\,V,$$
> donde $Q = W_q\,p$ y las filas de $K$ y $V$ son $W_k\,e_i$ y $W_v\,e_i$
> respectivamente.
>
> *Demostración.* El término $i$-ésimo de $S/Z$ es
> $\big[\exp(\alpha_i/\sqrt d)/Z\big]\,V_i = w_i\,V_i$, con $w_i$ y $\alpha_i$ de la
> Definición 1; sumando en $i$, $S/Z = b$. Por otra parte, la $i$-ésima componente de
> $\operatorname{softmax}(QK^{\top}/\sqrt d)$ es
> $\exp(\langle Q, K_i\rangle/\sqrt d)\,/\,\sum_j \exp(\langle Q, K_j\rangle/\sqrt d)
> = w_i$, porque $Q = N$ y $K_i = C_i$; la agregación por valores da
> $\sum_i w_i\,V_i = b$. $\blacksquare$

> **Observación (lectura ingenua).** La partición alternativa $(V\cdot Q)/K$ es
> dimensionalmente incoherente. Las condiciones $C$ intervienen **dos veces a través
> de un solo *softmax***: en los pesos del numerador y, contraídas a escalar, en el
> denominador $Z(C)$ — una sola cantidad leída de dos formas, no dos cantidades.

La computación de la Proposición 1 es el mecanismo de **atención** de Vaswani et al.
(2017): la valencia es $QK^{\top}$, los pesos son la función *softmax*, la conducta
es la agregación por valores y la locomoción es la conexión residual. La identidad
hace del eslogan de campo una **computación exacta**, no una analogía. El contenido de la
Proposición 1 no está en el álgebra —inmediata una vez leído el eslogan como en la
Definición 2— sino en el **modelado**: que la formalización *mínima* del campo lewiniano
(valencia bilineal más contemporaneidad como normalización) sea *exactamente* la atención
de producto escalar escalado, y no una de muchas formas posibles. La misma
computación admite otras dos lecturas equivalentes —como ciclo de codificación
predictiva y como promedio térmico—, alineadas término a término en el Apéndice C.

La conducta $b$ no es una etiqueta ni una elección discreta: es un **vector de
transformación** —el *output* del agente en cada paso, como el de un modelo de
lenguaje— que se aplica al estado.

## 3. Dos jugadores: la persona y el entorno

Falta lo esencial: **el entorno no es pasivo**. La misma forma de §2 lo modela —tiene
sus propios valores, necesidades y condiciones, y por tanto su propia conducta— y en
un grupo, una institución o una relación reorganiza sus valencias en respuesta a cómo
se mueve la persona, arrastrando sus atractores $e^\star$. Es un segundo jugador. Puede
leerse a $P$ como el agente consciente —la necesidad que consulta— y a $E$ como el
campo o el **inconsciente**, que también quiere y responde. Y como la persona, el
entorno **maximiza sus propias transiciones** —sus conductas alcanzables—: por eso la
meta que ella persigue se mueve, porque el entorno persigue la suya (§5).

Cada jugador tiene una inercia. Llamamos $\lambda'$ a la **identidad** de la persona
(la prima la distingue del autovalor $\lambda$ de $E$ en §7) —cuánto conserva su
estructura frente a la presión— y $\mu'$ a la **norma** del entorno
—cuánto conserva sus valencias: la cultura, lo instituido—. Así $B = f(P, E)$ se
realiza como una función sobre **dos matrices** que se autorregulan, cada una contra
una copia lenta de sí misma —un juego de **auto-destilación**: cada jugador se mide
contra su propia versión anterior—; $\lambda'$ y $\mu'$ fijan las escalas de tiempo
del juego. La cantidad que gobierna su desenlace es la que aparece al ponerlo en
movimiento (§5).

Explícitamente, cada jugador ancla su actualización a una copia lenta de sí —su
*teacher* por media móvil exponencial, $p'_t$ y $E'_t$—. Para la persona,
$$p_{t+1} \;=\; (1-\lambda')\,p_t \;+\; \lambda'\,p'_t \;+\; \eta\, b^{P}_t(p_t, E_t),$$
y el entorno actualiza su estado —regiones y valencias— por la forma **simétrica**, con
$(\mu',\,E'_t,\,b^{E}_t)$ en lugar de $(\lambda',\,p'_t,\,b^{P}_t)$, donde $b^{P}$ y
$b^{E}$ son las conductas de §2 de cada jugador. Así $\lambda',\mu'\in[0,1]$ dejan de ser
glosa: son el peso del anclaje a la propia versión anterior —la rigidez de la identidad y
de la norma— y fijan las escalas de tiempo. Linealizando alrededor de un punto fijo, la
continuación de cada jugador queda gobernada por el radio espectral del Jacobiano de este
mapa —el objeto $|\lambda|,\ \rho$ de §7 y del Apéndice B (Proposición 4)—; el caso lineal
bilateral se resuelve por completo en la Proposición 3.

## 4. La vida como secuencia: nacimiento, muerte y el juego

Si la conducta es un vector de transformación emitido paso a paso, la vida es una
**secuencia autoregresiva**: $p_{t+1} = p_t + \eta\, b_t$, un estado que se genera a
sí mismo token a token. Conviene marcar sus extremos con dos símbolos: un token de
inicio $\langle s\rangle$ —el **nacimiento**, que abre la secuencia— y uno de fin
$\langle/s\rangle$ —la **muerte**, que la cierra—. La vida es lo que va entre ambos.

Esto reencuadra el objetivo. Ni la persona ni el entorno juegan para *ganar* —para
alcanzar $\langle/s\rangle$—: juegan para **seguir jugando**, para diferir
$\langle/s\rangle$. Es la distinción de Carse (1986) entre juegos finitos e infinitos:
un juego finito se juega para terminar; uno infinito, para continuar. Maximizar las
conductas alcanzables —mantener abiertas las transiciones posibles— es, en el fondo,
mantenerse en el juego. La libertad, veremos, es precisamente el margen que permite
seguir.

Conviene decir en qué registro va esta sección: es una **lente**, no una derivación. La
ecuación $p_{t+1}=p_t+\eta\,b_t$ es la misma de §2; lo que §4 añade es *leerla* como una
vida, con $\langle s\rangle,\langle/s\rangle$ como estados de frontera —y $\langle/s\rangle$
formalizable como un estado **absorbente** (norma nula; cf. $|\lambda|=0$ en §7)—. Nada del
argumento de §5–§6 depende de esta lectura; sí la ilumina.

## 5. Metas que se mueven: persecución y acoplamiento

Antes de que la meta se mueva ya hay un problema: quien avanza hacia un destino cuya
distancia desconoce, con un recurso agotable, enfrenta un compromiso —ir más rápido
acorta el tiempo pero consume más que proporcionalmente, y con la distancia
desconocida no hay óptimo calculable, sólo criterios—. Ese fondo estático no se usa
en lo que sigue; lo que importa es la estructura que aparece cuando la meta se mueve
*y responde* —cuando la meta es el entorno de §3 jugando su propio juego—. Entonces
el problema es una **persecución**.

> **Definición 3 (curva de reacción y acoplamiento).** Sea $s(t)$ la **brecha** —la
> distancia a la meta— y sean $v \ge 0$ el esfuerzo propio y $u \ge 0$ el de la meta,
> con
> $$\dot{s} = u - v.$$
> Suponemos que, en un entorno del punto de operación, la respuesta de la meta es una
> función de clase $C^1$ del esfuerzo propio, $u = u(v)$: la **curva de reacción**.
> La **tasa de cierre** es $r(v) := v - u(v)$ —con $\dot s = -r(v)$— y el
> **acoplamiento** es
> $$\gamma(v) := u'(v), \qquad \text{de modo que} \qquad r'(v) = 1 - \gamma(v).$$

La suavidad $C^1$ es una hipótesis de **régimen**, no universal: donde el entorno cambia de
régimen de golpe, $u(v)$ es discontinua; donde hay histéresis, multivaluada; y sólo se la
supone **estacionaria** durante el sondeo (Proposición 2). En esos puntos $\gamma$ no está
definido y la medida vale sólo **localmente**, entre discontinuidades —coherente con su
carácter local y relativo (§9)—.

La **alcanzabilidad** exige que exista un esfuerzo con $v > u(v)$: la curva de reacción
debe cruzar por debajo de la diagonal de $45^\circ$. Pero la pregunta operativa no es
sólo si se puede alcanzar, sino qué pasa cuando uno **empuja más fuerte**, y eso lo
decide el signo de $1-\gamma$ (Figura 1):

| Régimen | Condición | Al acelerar | Lectura |
|---|---|---|---|
| Zenón | $\gamma < 1$ | la brecha cierra más rápido | alcanzable (se *siente* asintótico, es finito) |
| Cinta | $\gamma = 1$ | no cambia nada | filo de cuchillo |
| Reina Roja | $\gamma > 1$ | cierra más lento o se abre | empujar es contraproducente |

Las tres tienen una imagen. **Zenón**: Aquiles y la tortuga —parece que se escapa por
un pelo, pero se la alcanza porque los pasos se achican—. **Cinta**: una escalera
mecánica que baja mientras uno sube al mismo paso. **Reina Roja**: cuanto más se
corre, más corre el otro; hay que "correr para quedarse en el mismo lugar". La
persecución a igual velocidad —el "león y el hombre" de Besicovitch— es la frontera
$\gamma = 1$.

![**Figura 1. La tricotomía del acoplamiento.** Curva de reacción $u(v)$ de la meta frente a la diagonal $u=v$ (línea punteada). Donde la curva queda por debajo de la diagonal, $v>u$ y la brecha se cierra (región alcanzable). La pendiente de la curva es $\gamma$: menor que 1 (Zenón, libre), igual a 1 (cinta, filo) o mayor que 1 (Reina Roja, cautivo). El signo de $1-\gamma$ —no la posición de la curva— decide qué pasa al acelerar.](../artifacts/fig1_tricotomia.png){width=78%}

## 6. La libertad como acoplamiento

Las capas se juntan aquí. En el campo de §2–§3 la persona empuja hacia su meta; el
entorno, segundo jugador, contra-adapta sus valencias, y ese arrastre en respuesta al
esfuerzo es la curva de reacción $u(v)$ de la Definición 3. El acoplamiento
$\gamma = u'(v)$ es la ganancia con que el entorno responde a lo que la persona hace.
Sobre esa cantidad:

> **Definición 4 (libertad-de-meta).** En las condiciones de la Definición 3, la
> **libertad** de una persona respecto de una meta, en un campo dado y en un punto de
> operación $v$, es el margen
> $$\mathcal{L}(v) := r'(v) = 1 - \gamma(v),$$
> el progreso neto que compra cada unidad de esfuerzo. La persona es **libre**
> respecto de esa meta cuando $\gamma < 1$; el grado de libertad es la magnitud de
> $1-\gamma$.

Ésta es la primera de **dos** libertades: mide si uno puede *cambiar el mundo*
(cerrar la brecha). La segunda —si uno puede *seguir siendo uno mismo*— es el objeto
de §7. La tricotomía de §5 se vuelve una taxonomía de campos: **libres**
($\gamma<1$), **de cinta** ($\gamma=1$, libertad-de-meta nula) y **cautivos**
($\gamma>1$, libertad negativa: el esfuerzo se vuelve en contra). Cuatro
consecuencias la precisan.

**La libertad no se siente; se mide.** A esfuerzo *constante* uno observa $\dot s =
u(v)-v$ —el *valor* de la reacción en un punto— pero nada de su *pendiente* $\gamma$;
una persecución a velocidad fija no puede distinguir Zenón de Reina Roja. La libertad
no es introspectable desde una conducta invariante: de ahí la ilusión de sentirse
atrapado siendo libre, y su recíproca.

**El test operativo.** Para conocer $\gamma$ hay que *variar* el esfuerzo (excitación
persistente). La forma mínima usa dos niveles:

> **Proposición 2 (el test de dos niveles).** Sea $u(\cdot)$ de clase $C^1$ en
> $[v_1, v_2]$ y estacionaria durante el sondeo, y obsérvese la brecha bajo dos
> niveles de esfuerzo $v_1 < v_2$, con mediciones
> $\dot s_k = u(v_k) - v_k + \varepsilon_k$ y ruido de media cero,
> $\mathbb{E}[\varepsilon_k] = 0$. Entonces el estimador
> $$\hat{\gamma} := 1 + \frac{\Delta \dot s}{\Delta v}, \qquad
> \Delta\dot s := \dot s_2 - \dot s_1, \quad \Delta v := v_2 - v_1,$$
> satisface
> $$\mathbb{E}[\hat\gamma] \;=\; \frac{u(v_2)-u(v_1)}{v_2-v_1} \;=\; \gamma(\xi)
> \quad \text{para algún } \xi \in (v_1, v_2);$$
> en particular, si $\gamma$ es constante en el tramo, $\hat\gamma$ es insesgado.
>
> *Demostración.* $\mathbb{E}[\Delta\dot s] = [u(v_2)-v_2] - [u(v_1)-v_1] =
> \Delta u - \Delta v$, de modo que $\mathbb{E}[\hat\gamma] = 1 + \Delta u/\Delta v -
> 1 = \Delta u/\Delta v$, que por el teorema del valor medio es $\gamma(\xi)$ con
> $\xi \in (v_1, v_2)$. $\blacksquare$

La lectura es directa: si al acelerar la brecha cierra más rápido
($\Delta\dot s<0$), $\hat\gamma<1$, campo libre; si no cambia, filo; si cierra más
lento o se abre, $\hat\gamma>1$, campo cautivo —conviene dejar de empujar y cambiar
el juego—. Con ruido i.i.d. de distribución conocida, la decisión «¿libre o cautivo?»
—$H_0:\gamma\ge 1$ frente a $H_1:\gamma<1$— admite una prueba **secuencial** (Wald, 1945):
tras cada par de sondeos se acumula el log-cociente de verosimilitudes
$\ell_n = \sum_{k\le n}\ln\!\big[f_1(\dot s_k)/f_0(\dot s_k)\big]$ y se detiene en cuanto
cruza uno de dos umbrales, $\ln\frac{\beta}{1-\alpha}$ (declarar cautivo) o
$\ln\frac{1-\beta}{\alpha}$ (declarar libre), fijados por las tasas de error $\alpha,\beta$
buscadas. Entre las pruebas con esas garantías, es la que **minimiza el número esperado de
sondeos** —y con ello el progreso gastado en medir (véase abajo)—.

**Conocer la propia libertad cuesta.** Cada sondeo —desviar el esfuerzo de la
persecución codiciosa para medir la respuesta— gasta progreso a cambio de información.
Es control dual (Feldbaum, 1960–1961): medir la libertad tiene precio.

**La barrera es dinámica.** $\gamma > 1$ no está en el espacio vital —no hay región
bloqueada— sino en el **acoplamiento**: el campo cancela el esfuerzo sin ningún muro.

Esta libertad mide el poder de cambiar el mundo. Queda la otra cara: la capacidad de
seguir siendo uno mismo mientras se lo intenta.

## 7. La segunda libertad: identidad y continuación

Las cuatro afirmaciones de §6 tienen una versión al nivel de los **dos jugadores** de
§3, donde los estados son matrices y sus transiciones, transformaciones. Ahí aparece
una libertad **distinta** de la de §6. El par se confunde con facilidad porque ambas
tienen su umbral en un "uno", pero miden cosas diferentes: la libertad-de-meta
($1-\gamma$) mide **cambiar el mundo**; la libertad-de-continuación, que definimos
ahora, mide **seguir siendo uno mismo**. El Apéndice C muestra que corresponden a las
dos rutas con que un agente cierra su error (acción y percepción).

Un caso **ideal** ilumina la segunda. Cuando la persona es un **autovector del
entorno**,
$$E\,p = \lambda\, p,$$
el entorno la devuelve *en su misma dirección*, escalada por $\lambda$. Como esa
dirección invariante es un modo del propio entorno, en ese límite *la identidad de la
persona es la identidad del entorno*: uno es un modo de su mundo. El módulo de
$\lambda$ nombra los regímenes.

Con $|\lambda|<1$ el entorno **absorbe** a la persona: cada iteración del campo la
reduce hacia el modo dominante del entorno. Es la **socialización**.

Con $|\lambda|>1$ la **amplifica**: el campo devuelve más de lo que recibe. Es el
**liderazgo**; sin acotar, la amplificación escala sin freno y el sistema entra en el
régimen de la Reina Roja. Esta dinámica de amplificación mutua es la de los mercados
en telaraña (Kaldor, 1934), las carreras armamentistas (Richardson, 1960) y la Reina
Roja evolutiva (Van Valen, 1973; Dawkins y Krebs, 1979).

Con $|\lambda|=1$ la **preserva**: un **equilibrio dinámico** sostenido —el
cuasi-equilibrio estacionario de Lewin—, el filo donde la persona puede **seguir
jugando** siendo ella misma.

> **Definición 5 (libertad-de-continuación, caso ideal).** En el límite ideal
> $E\,p = \lambda\,p$, la iteración del campo escala la norma de la persona como
> $\|E^t p\| = |\lambda|^t \|p\|$. La persona **continúa** si y sólo si
> $|\lambda| = 1$: con $|\lambda|<1$ se disuelve ($\|E^t p\| \to 0$) y con
> $|\lambda|>1$ explota ($\|E^t p\| \to \infty$). La **libertad-de-continuación** es
> la capacidad de sostenerse en ese filo; es **máxima** en $|\lambda| = 1$.

Pero ese encaje perfecto es **raro**: casi ninguna persona es un autovector de su
entorno. En general el campo la **transforma** —la rota, la mezcla—, y la identidad
no está dada: se **defiende**. El juego de auto-destilación de §3 es justamente ese
trabajo —sostener una dirección propia frente a un entorno que tiende a arrastrarla
hacia su modo dominante—, y $\lambda'$ es entonces la rigidez de esa defensa, no un
hecho espectral. El autovalor nombra el límite; en el caso general, la
libertad-de-continuación es cuánto esa defensa se sostiene —formalizada, al nivel lineal,
como el radio espectral del Jacobiano del juego acoplado, $\rho(J)=1$ (Proposición 4,
Apéndice B)—.

**Estatuto de $\lambda'$.** A diferencia de $\gamma$ (Definición 3) y del autovalor
$\lambda$ de $E$, los parámetros $\lambda'$ y $\mu'$ no son cantidades *medidas* sino **de
diseño**: el peso del anclaje en la dinámica acoplada de §3. En el límite ideal coinciden
con el espectro, $\lambda' = \lambda$; fuera de él, la continuación se lee como la
estabilidad local de esa dinámica —el radio espectral de su Jacobiano, $\rho(J)=1$
(Proposición 4)—, y sólo la **calibración empírica** de $\lambda'$ queda para el trabajo de
implementación.

Los dos puntos especiales, $0$ y $1$, completan el cuadro y muestran que las dos
libertades no son simétricas:

| valor | $\gamma$ (libertad-de-meta $=1-\gamma$) | $|\lambda|$ (libertad-de-continuación, **máxima en $|\lambda|=1$**) |
|---|---|---|
| $=1$ | cinta: libertad-de-meta **nula** (el esfuerzo no cierra la brecha) | filo: continuación **máxima** (la persona se preserva) |
| $=0$ | entorno inerte: libertad-de-meta **máxima** ($1-\gamma=1$); con $\gamma<0$ el campo *ayuda* | aniquilación ($E\,p=0$): continuación **nula**, un $\langle/s\rangle$ por absorción total |

La asimetría es estructural: $\gamma$ mide **resistencia** —su punto neutro es $0$
(nada de resistencia = libre)— y la libertad es un **margen** $1-\gamma$ con cruce en
$\gamma=1$; en cambio $|\lambda|$ mide **preservación** —su punto neutro es $1$
(identidad intacta)— y la libertad es un **filo** con muerte a ambos lados:
$|\lambda|=0$ (disolución) y $|\lambda|\to\infty$ (explosión) son **los dos** un
$\langle/s\rangle$, y sólo $|\lambda|=1$ es vida.

## 8. Un ejemplo concreto: autómatas celulares

Todo lo anterior tiene un modelo donde se lo ve correr. En un autómata celular el
**tablero** es el entorno $E$, un **subconjunto de celdas** —un patrón— es la persona
$P$, y la **regla** de actualización las **acopla** —de ella se induce el acoplamiento
$\gamma$, la sensibilidad de la respuesta del entorno al esfuerzo—.

Y hay más que ilustración: la regla **es** la conducta de §2 en un límite. Para cada
jugador, su **regla** es la subjetividad $S = V\cdot N$ —la tabla de la regla es el valor
$V$ **indexado por** las condiciones-vecindario $C$—, y su **forma** —el patrón: un glider,
un bloque— es $C$; aplicar la regla a la forma es $(V\cdot N)/C$. A **temperatura cero**
($\sqrt d \to 0$) el *softmax* de la Proposición 1 colapsa en un $\arg\max$: una búsqueda
dura que devuelve el valor del vecindario que coincide —exactamente una regla determinista
de autómata—. Así **Conway–Wolfram es el rincón de temperatura cero de la misma
computación** —la conducta máximamente enfocada, $H(w)\to 0$ del Apéndice C—, no una
analogía. (Persona y tablero pueden portar **reglas distintas**, una atención cada uno; el
autómata clásico de regla única es el caso en que coinciden.) Lo que sigue siendo
**heurístico** es la otra afirmación —la alineación de las cuatro clases con los regímenes
por el signo de $\Lambda$—: son dos puentes distintos, uno exacto y uno conjetural.

En el *Game of Life* de Conway (Gardner, 1970) toda la dinámica emerge de reglas
locales de nacimiento, supervivencia y muerte. Un **glider** que se desplaza por el
tablero es **locomoción** pura; un *still life* (un bloque) es un punto fijo, $b\to 0$;
un **oscilador** es un autovector, un modo periódico; un **cañón de gliders** genera
estructura sin fin —es un juego infinito, difiere $\langle/s\rangle$—; una semilla es
$\langle s\rangle$ y un patrón que se extingue es $\langle/s\rangle$. Wolfram (1984,
2002) clasificó el comportamiento de estos sistemas en **cuatro clases** que **se alinean
con** nuestros regímenes, leídas por el signo del exponente de Lyapunov máximo $\Lambda$
(Figura 2):
la Clase 1 se apaga (un $\langle/s\rangle$ trivial) y la Clase 2 es fija o periódica
—ambas con $\Lambda\le 0$, orden—; la Clase 3 es caótica ($\Lambda>0$, fuga); y la
Clase 4 —estructuras complejas que interactúan, como la regla 110, que es Turing-completa
(Cook, 2004)— se ubica **cerca del borde del caos** ($\Lambda\approx 0$), la hipótesis de
Langton (1990) sobre el filo donde la computación es más rica. Es una alineación
heurística, no una equivalencia; el Apéndice B da el objeto formal correcto ($\Lambda$,
no el radio espectral $\rho$), sus límites y el único puente demostrable (Proposición 3).

![**Figura 2. Los cuatro regímenes de Wolfram.** Diagramas espacio-tiempo de cuatro autómatas celulares elementales evolucionados desde la **misma** condición inicial aleatoria (el tiempo baja; celda viva = tinta). Ordenados por el signo del exponente de Lyapunov máximo $\Lambda$: orden (Clases 1–2, $\Lambda\le 0$), el **borde** (Clase 4, regla 110, $\Lambda\approx 0$) y caos (Clase 3, regla 30, $\Lambda>0$). Las reglas son exactas y deterministas: es una simulación, no un esquema.](../artifacts/fig2_ca_regimes.png){width=100%}

El ejemplo cierra el argumento con una pieza inesperada. Wolfram llama
**irreducibilidad computacional** al hecho de que, para saber qué hará un sistema así,
no hay atajo: hay que *correrlo*. Es exactamente nuestra **no-introspección**: no se
puede diagnosticar el régimen mirando el estado; hay que perturbar y observar la
respuesta. La afirmación central de este trabajo —la libertad se mide, no se siente—
recibe aquí un respaldo independiente.

## 9. Alcance y conclusión

La medida es **local y relativa**: $\gamma$ se define respecto de una meta y un campo, y
$\mathcal{L}=1-\gamma$ es la derivada de la tasa de cierre en un punto de operación;
nada obliga a que $\gamma$ sea constante. No es una medida global ni lleva carga moral:
un campo puede ser liberador para una meta y cautivo para otra. Tampoco afirma que toda
situación humana se reduzca a una brecha escalar; $s$ y $v$ son la forma más simple
donde la definición se ve con nitidez, y el juego de dos matrices de §3 es su
generalización natural.

Los dos niveles del argumento se leen bien en la clave del autómata (§8). La **conducta**
paso a paso —la forma $C$, el vector $b$: la regla **aplicada**— es la capa rápida que aquí
se formaliza. Que la **regla** misma —la subjetividad $S$, la ruta de percepción— se
**actualice** en el tiempo es la capa lenta, y su **mecanismo** es la **atención mutua**
entre los jugadores (el juego de auto-destilación de §3): cada uno porta su regla y se
atienden, y ese atenderse la reescribe. Una teoría **completa** de esa dinámica de
actualización —convergencia y estabilidad del meta-mapa sobre $S$— queda como trabajo
futuro; el material suplementario la ordena como una escalera de casos.

Con esas salvedades, la conclusión es una sola frase. Libre no es quien no tiene
barreras, sino aquel cuyo esfuerzo no es cancelado por el campo —quien puede seguir
jugando—; y como eso no se percibe desde adentro, saberlo exige perturbarse y mirar la
respuesta.

## Apéndice A. Símbolos y equivalencias

Un símbolo, un significado. El vocabulario **operativo** del cuerpo es siempre la columna
izquierda (el objeto de campo); las equivalencias de la derecha son puentes de
**trazabilidad** —una lectura a la vez—, no capas que el argumento use en paralelo. El
cuerpo (§2–§7) habla en campo; sólo el Apéndice C exhibe las tres lecturas juntas, y para
un único fin: mostrar que son la misma computación. La columna derecha da ese equivalente
en la literatura para que cada término sea rastreable; la concordancia completa, con los
avisos de homónimos, está en el material suplementario (`sources/bibliografia.md`).

| Símbolo | Significado | Equivalente en la literatura |
|---|---|---|
| $p,\ E,\ e_i$ | persona / entorno / región | *life space*, $B=f(P,E)$ (Lewin) |
| $N$ | necesidad (lo que se consulta) | *query* $Q$ (Vaswani) |
| $C_i$ | condiciones (claves) | *keys* $K$ (Vaswani) |
| $V_i$ | valores | *values* $V$ (Vaswani) |
| $\alpha$ | valencia (afinidad $\langle N, C_i\rangle$) | *valence* (Lewin) |
| $b$ | conducta = vector de transformación | *output* / conexión residual (Vaswani) |
| $Z,\ \mathcal{F}$ | partición del *softmax* / energía libre $\mathcal{F}=-\ln Z$ | *partition function* / *free energy* (física estadística; Friston 2010) · ⚠ $\mathcal{F}\neq F$ (combustible) ni $\Phi$ (potencial) |
| $H$ | entropía de Shannon de la conducta, $-\sum_i w_i\ln w_i$ | *entropy* (Shannon 1948); $\mathcal{F}=\langle E\rangle-H$ con $E_i=-\alpha_i/\sqrt d$ (Jaynes 1957) · ⚠ entropía ≠ complejidad |
| $\langle s\rangle,\ \langle/s\rangle$ | nacimiento / muerte (tokens) | juego finito / infinito (Carse) |
| $\lambda',\ \mu'$ | identidad / norma (parámetros programáticos, §3 y §7) | auto-destilación / *teacher* EMA (aprendizaje profundo); en el límite ideal $\lambda'=\lambda$ |
| auto-destilación | autorregulación de cada jugador contra una copia lenta de sí (§3) | *self-distillation* (aprendizaje profundo) |
| $s,\ u,\ v$ | brecha / esfuerzo meta / esfuerzo propio | persecución (Isaacs) |
| $\gamma = u'(v)$ | acoplamiento | ⚠ no la $\beta$ de Richardson (fatiga) ni la de Wald (error II); ≈ coef. de reacción $k,l$ (Richardson), pendientes oferta/demanda (Kaldor) |
| $\mathcal{L} = 1-\gamma$ | libertad-de-meta (Definición 4) | — |
| $\rho$ | radio espectral del mapa acoplado **linealizado** (nivel operador, §7) | régimenes por $|\lambda|$ |
| $\Lambda$ | exponente de Lyapunov máximo (régimen **no lineal**, p. ej. autómatas celulares) | signo de $\Lambda$ ↔ clases de Wolfram (Apéndice B) |

## Apéndice B. Autómatas celulares: régimen dinámico y borde del caos

La §8 usa los autómatas celulares como modelo visible. Aquí se precisa en qué sentido las
cuatro clases "se alinean" con nuestros regímenes, y por qué la alineación es una analogía
y no una igualdad.

**El objeto correcto es $\Lambda$, no $\rho$.** Un autómata celular es un mapa **no lineal**
sobre secuencias de símbolos: salvo las reglas *aditivas* (90, 150, linealizables sobre
$\mathrm{GF}(2)$), no existe un operador lineal cuyo radio espectral $\rho$ gobierne la
dinámica, y para las reglas interesantes (30, 110) $\rho$ carece de referente. La cantidad
que sí ordena las clases es el **exponente de Lyapunov máximo** $\Lambda$ (Wolfram, 1984):
$\Lambda<0$ orden (Clases 1–2), $\Lambda>0$ caos (Clase 3), $\Lambda\approx 0$ marginal
(Clase 4). El radio espectral $\rho$ y los autovalores $|\lambda|$ quedan reservados para el
**nivel de operador lineal** de §7 —el mapa acoplado linealizado localmente (Jacobiano)—,
no para el autómata.

**$|\lambda|=1$ es necesaria, no suficiente, para la Clase 4.** Un oscilador (un *blinker*)
es un modo periódico neutro, $|\lambda|=1$, y sin embargo es **Clase 2**, no borde del caos
ni Turing-completo. La estabilidad marginal lineal no equivale a la complejidad de la Clase 4:
es una condición que ésta comparte con la Clase 2 periódica.

**El borde del caos es una hipótesis, no un teorema.** La asociación Clase 4 ↔ borde del
caos ↔ computación es la conjetura de Langton (1990) y Packard, y fue **puesta en cuestión**
por Mitchell, Hraber y Crutchfield (1993): al evolucionar autómatas por algoritmo genético
para computar, las reglas capaces no se concentraron en el valor crítico predicho. Y la
universalidad de la regla 110 (Cook, 2004) es un hecho **computacional**, independiente de
cualquier medida de marginalidad dinámica. Por eso §8 enuncia la correspondencia como
alineación heurística.

**El único puente riguroso $\gamma\leftrightarrow\lambda$ es el caso lineal.** Cuando la
reacción es lineal y bilateral, las pendientes de reacción determinan exactamente los
autovalores del sistema acoplado:

> **Proposición 3 (caso lineal bilateral).** Considérese el juego en que cada jugador
> ajusta su esfuerzo como función afín del esfuerzo del otro en el paso anterior,
> $$v_{t+1} = a\,u_t + v_0, \qquad u_{t+1} = c\,v_t + u_0,$$
> con pendientes de reacción $a, c \ge 0$ (el modelo de Richardson, 1960, y la
> telaraña de Kaldor, 1934). Sea $M = \begin{pmatrix} 0 & a \\ c & 0 \end{pmatrix}$
> la parte lineal del sistema. Entonces:
> **(i)** los autovalores de $M$ son $\lambda_\pm = \pm\sqrt{ac}$, y el punto fijo es
> estable si y sólo si $ac < 1$;
> **(ii)** la pendiente de la reacción **compuesta** —el mapa $v_t \mapsto v_{t+2}$—
> es $ac = \lambda_\pm^2$, de modo que el umbral "pendiente compuesta $=1$" es
> exactamente un autovalor cruzando el círculo unidad;
> **(iii)** si la persona traslada uno a uno el esfuerzo observado ($a = 1$, la
> persecución a igual velocidad), entonces $|\lambda_\pm| = \sqrt{c} = \sqrt{\gamma}$
> y $|\lambda| = 1 \iff \gamma = 1$.
>
> *Demostración.* (i) $\det(M - \lambda I) = \lambda^2 - ac$, de donde
> $\lambda_\pm = \pm\sqrt{ac}$; un mapa afín $x_{t+1} = Mx_t + b$ converge a su punto
> fijo si y sólo si el radio espectral de $M$ es menor que 1, es decir
> $\sqrt{ac} < 1 \iff ac < 1$. (ii) Componiendo dos pasos,
> $v_{t+2} = a(c\,v_t + u_0) + v_0 = ac\,v_t + (a\,u_0 + v_0)$: la pendiente es
> $ac = \lambda_\pm^2$, y $|ac| = 1 \iff |\lambda_\pm| = 1$. (iii) Con $a = 1$, la
> curva de reacción del entorno tiene pendiente $\gamma = c$ y
> $|\lambda_\pm| = \sqrt{c}$. $\blacksquare$

Fuera del caso lineal e ideal, la continuación no queda sin objeto: es la estabilidad
**local** del juego acoplado de §3.

> **Proposición 4 (continuación en el caso general, nivel lineal).** Sea $F$ el mapa
> acoplado de §3 para la persona,
> $p_{t+1} = F(p_t, E_t) = (1-\lambda')\,p_t + \lambda'\,p'_t + \eta\, b^{P}(p_t, E_t)$,
> de clase $C^1$, y sea $p^\star$ un punto fijo. Una perturbación evoluciona, a primer
> orden, como $\delta p_{t+1} = J\,\delta p_t$ con $J := \partial F/\partial p\big|_{p^\star}$,
> de modo que $\limsup_t \|\delta p_t\|^{1/t} = \rho(J)$, el **radio espectral** de $J$.
> Entonces la persona **continúa** —su identidad ni se disuelve por absorción hacia
> $p^\star$ ($\rho(J)<1$) ni explota ($\rho(J)>1$)— si y sólo si $\rho(J)=1$. En el límite
> ideal en que $E$ actúa como escalar sobre una dirección invariante, esa dirección es
> autovector de $J$ y $\rho(J)=|\lambda|$: se recupera la Definición 5. Fuera de él,
> $\rho(J)$ es la **generalización espectral** de $|\lambda|$, y el régimen no lineal
> global lo gobierna el exponente de Lyapunov máximo $\Lambda$, del que $\rho(J)$ es la
> especialización lineal local.
>
> *Demostración.* La linealización de $F$ ($C^1$) alrededor de $p^\star$ da
> $\delta p_{t+1}=J\,\delta p_t$, luego $\delta p_t = J^t\,\delta p_0$ y, por la fórmula
> de Gelfand, $\limsup_t\|J^t\|^{1/t}=\rho(J)$. Así $\|\delta p_t\|\to 0$ si $\rho(J)<1$ y
> diverge exponencialmente si $\rho(J)>1$; el filo $\rho(J)=1$ es la frontera entre ambos
> (con crecimiento a lo sumo **polinómico**, según la estructura de Jordan de los modos
> sobre el círculo unidad). La identificación $\rho(J)=|\lambda|$ en el caso escalar es
> inmediata. $\blacksquare$

Los tres "unos" del argumento —la diagonal de $45^\circ$ ($\gamma=1$, **escalar**), el
círculo unidad ($|\lambda|=1$, **operador lineal**) y $\Lambda=0$ (**flujo no lineal**)—
son **la misma frontera crítica —entre contraerse y expandirse— descrita a tres escalas
crecientes**: cada una generaliza a la anterior (el escalar es el caso 1-D; $|\lambda|$
lo lleva a muchas direcciones de un operador; $\Lambda$ lo lleva al régimen no lineal,
vía Jacobiano $\to$ SVD $\to$ Lyapunov). La Proposición 3 las colapsa exactamente en el
caso lineal y la Proposición 4 fija el peldaño intermedio (operador, $\rho(J)=1$); en general
se usa el objeto propio de cada escala.

## Apéndice C. Tres lecturas de la misma computación

La conducta de §2 es un solo objeto —el eslogan de campo $(V\cdot N)/C$— con **tres**
relecturas equivalentes. La identidad de la Proposición 1 se lee, término a término,
como atención, como un ciclo de codificación predictiva y como un promedio térmico (la
primera columna es el objeto de campo; las otras tres, sus lecturas):

| Componente | $(V\cdot N)/C$ (campo) | Atención (Vaswani 2017) | Codificación predictiva (Friston 2010) | Física estadística |
|---|---|---|---|---|
| necesidad / consulta | $N$ | *query* $Q=W_q\,p$ | **prior** / predicción | campo aplicado (sesga las energías) |
| condiciones / opciones | $C$ | *keys* $K=W_k\,e_i$ | hipótesis / datos sensoriales | **microestados** $i$ |
| valores / contenido | $V$ | *values* $W_v\,e_i$ | consecuencia de cada hipótesis | **observable** $O_i$ |
| afinidad / valencia | $\alpha_i=\langle N,C_i\rangle$ | $Q K_i^{\top}$ | (log)verosimilitud | energía $-E_i$ (con $E_i=-\alpha_i$) |
| escala | $\sqrt d$ | escalado $1/\sqrt d$ | precisión | **temperatura** $T=\sqrt d$ |
| pesos | $w_i=e^{\alpha_i/\sqrt d}/Z$ | *softmax* | **posterior** $p(i\mid\cdot)$ | distribución de **Boltzmann** |
| numerador $S=V\cdot N$ | $\sum_i e^{\alpha_i/\sqrt d}V_i$ | numerador sin normalizar | evidencia $\times$ valor | $\sum_i e^{-E_i/T}O_i$ |
| división $/C$ | $Z=\sum_j e^{\alpha_j/\sqrt d}$ | normalizador *softmax* | **evidencia** $p(y)$ | **función de partición** $Z$; $\mathcal{F}=-\ln Z$ |
| conducta $b=S/Z$ | $(V\cdot N)/C$ | $\operatorname{softmax}(QK^{\top}/\sqrt d)\,V$ | **media posterior** (percepto) | **promedio térmico** $\langle O\rangle$ |
| actualización | $p_{t+1}=p_t+\eta\,b_t$ | conexión residual | actualizar el prior / **inferencia activa** | relajación al equilibrio |

Las identidades que sostienen la tabla son exactas: el *softmax* **es** una distribución de
Gibbs, $Z$ **es** una función de partición (a la vez la evidencia $p(y)$ bayesiana), $b$ **es**
una media posterior y un promedio térmico, y $\mathcal{F}=-\ln Z$ **es** la energía libre.
(Una salvedad de escala: la tabla exhibe la temperatura real del *transformer*,
$T=\sqrt d$ con $E_i=-\alpha_i$, en la que $\mathcal{F}=-T\ln Z=-\sqrt d\,\ln Z$; la forma
compacta $\mathcal{F}=-\ln Z$ vale en la convención adimensional $T=1$,
$E_i=-\alpha_i/\sqrt d$ —la del párrafo de Shannon, abajo—. Difieren en el factor $\sqrt d$
y no se mezclan.) La columna predictiva es la lectura del **caso base** —la atención como un ciclo de percepción—:
la necesidad es el prior, la conducta el posterior, y la **inferencia activa** —actuar para
que el mundo coincida con la predicción— es el entorno-jugador de §3 y el acoplamiento
$\gamma$. (Aviso de homónimo: la energía libre $\mathcal{F}=-\ln Z$ no es el combustible $F$
—costo de aprendizaje— ni la energía-potencial $\Phi$; son parientes conceptuales, no el
mismo símbolo.)

**La moneda es la información (Shannon).** Todo este nivel es teoría de la información: los
pesos $w$ son una distribución de probabilidad, y su **entropía de Shannon**
$H(w)=-\sum_i w_i\ln w_i$ (Shannon, 1948) mide cuán **enfocada** ($H$ baja) o **difusa** ($H$
alta) es la conducta —la temperatura $\sqrt d$ la regula—. La energía libre se descompone como
$\mathcal{F}=\langle E\rangle-H$ —energía menos entropía, con energías escaladas
$E_i=-\alpha_i/\sqrt d$ y temperatura $1$, de modo que $\mathcal{F}=-\ln Z$ (el puente
entropía↔partición es Jaynes, 1957)—, y minimizar el error es minimizar la **sorpresa**
$-\ln p(y)$, la autoinformación de Shannon. Con un aviso que importa: **la entropía no es la
complejidad**. La entropía máxima es puro ruido (Clase 3, caos) y la nula es orden congelado
(Clase 1); la complejidad combinatoria —el borde del caos, la Clase 4— vive en entropía
**intermedia**, donde la estructura (la información mutua) es máxima. Por eso "más entropía" no
es "más libre": la libertad-de-continuación está en el filo, no en el caos.

**Las dos rutas de la inferencia activa son los dos términos de $S/C$.** Según la codificación
predictiva, minimizar el error admite exactamente dos caminos (Friston, 2010): **cambiar el
modelo interno** para adaptarse al mundo (percepción, aprendizaje) o **actuar sobre el
entorno** para que se adapte a las expectativas (acción, inferencia activa). En la libertad de
origen $S/C$ —a nivel **semántico** (subjetividad sobre condiciones), no como partición mecánica
del *softmax*, donde los valores $V$ también provienen del entorno— esas dos rutas son sus dos
términos:

| Ruta | Revisa | En $S/C$ | Acoplamiento | Libertad |
|---|---|---|---|---|
| **Percepción** — cambiarse para ajustarse al mundo | la subjetividad | numerador $S=V\cdot N$ (revalorar $V$, re-necesitar $N$) | $\mu'/\lambda'$: la cultura moldea la subjetividad (memes como priors; Dawkins, 1976) | continuación $|\lambda|$ |
| **Acción** — cambiar el mundo para ajustarlo a uno | las condiciones | denominador $C$ (actuar sobre $E$) | $\gamma$: el entorno reacciona al esfuerzo | de-meta $1-\gamma$ |

**Ninguna ruta es un escape libre.** El entorno alcanza a $C$ **reaccionando** (el
acoplamiento $\gamma$) y alcanza a $S$ **por transmisión cultural**: la cultura, la
norma $\mu'$, se instala como priors y compite con la identidad $\lambda'$ (memes:
Dawkins, 1976). De ahí las dos libertades de §6–§7: la de-meta $1-\gamma$ (¿puedo
cambiar el mundo?) y la de continuación (¿puedo cambiarme sin disolverme en la
cultura?). En el símil de un modelo de lenguaje, la ruta de acción vive en los
**tokens / el contexto** (rápido) y la de percepción en los **parámetros / los pesos**
(lento: el aprendizaje que la cultura imprime).

**La complejidad que importa en ambos términos es combinatoria**: nace de **cómo se
combinan** los elementos —necesidades, valores, condiciones—, no de cuántos hay. Es la
complejidad económica de Hidalgo–Hausmann (2009) —un país es rico según cómo combina
sus capacidades— y el principio de Wolfram y Conway —reglas simples que se combinan
generan comportamientos complejos (§8)—, aplicado también a la subjetividad $S$ (los
modos de valorar y necesitar).

**Y los umbrales son abruptos.** Como en la percolación (Broadbent y Hammersley,
1957), un solo elemento nuevo —un meme, una capacidad— puede cruzar un umbral crítico
y reorganizar el sistema de golpe: es el **insight** del lado de $S$, o el **tipping
point** del lado de $C$ (Granovetter, 1978). Es una criticidad de conectividad,
análoga —no idéntica— a la marginalidad dinámica del Apéndice B. Es la vieja
distinción entre cambiar el mundo y cambiarse a uno mismo —la de Lewin entre
intervenir sobre $E$ o sobre $P$—, ahora con un acoplamiento en cada término.

## Referencias

1. Lewin, K. (1936). *Principles of Topological Psychology*. Nueva York: McGraw-Hill. doi:10.1037/10019-000
2. Lewin, K. (1943). Defining the "field at a given time". *Psychological Review*, 50(3), 292–310. doi:10.1037/h0062738
3. Vaswani, A. et al. (2017). Attention is all you need. *Advances in Neural Information Processing Systems* 30. arXiv:1706.03762
4. Carse, J. P. (1986). *Finite and Infinite Games: A Vision of Life as Play and Possibility*. Nueva York: The Free Press. ISBN 978-1-4767-3171-1
5. Isaacs, R. (1965). *Differential Games*. Nueva York: Wiley.
6. Littlewood, J. E. (1953). *A Mathematician's Miscellany*. Londres: Methuen (rev. Cambridge University Press, 1986). [problema del "león y el hombre", atribuido a Besicovitch]
7. Richardson, L. F. (1960). *Arms and Insecurity* (N. Rashevsky y E. Trucco, eds.). Pittsburgh: Boxwood Press.
8. Kaldor, N. (1934). A classificatory note on the determinateness of equilibrium. *The Review of Economic Studies*, 1(2), 122–136. doi:10.2307/2967618
9. Van Valen, L. (1973). A new evolutionary law. *Evolutionary Theory*, 1, 1–30.
10. Dawkins, R. y Krebs, J. R. (1979). Arms races between and within species. *Proceedings of the Royal Society B*, 205(1161), 489–511. doi:10.1098/rspb.1979.0081
11. Wald, A. (1945). Sequential tests of statistical hypotheses. *Annals of Mathematical Statistics*, 16(2), 117–186. doi:10.1214/aoms/1177731118
12. Feldbaum, A. A. (1960–1961). Theory of dual control, I–IV. *Automation and Remote Control*, 21–22.
13. Gardner, M. (1970). Mathematical Games: the fantastic combinations of John Conway's new solitaire game "life". *Scientific American*, 223(4), 120–123.
14. Wolfram, S. (1984). Universality and complexity in cellular automata. *Physica D*, 10(1–2), 1–35. doi:10.1016/0167-2789(84)90245-8
15. Wolfram, S. (2002). *A New Kind of Science*. Champaign: Wolfram Media. ISBN 1-57955-008-8
16. Cook, M. (2004). Universality in elementary cellular automata. *Complex Systems*, 15(1), 1–40.
17. Langton, C. G. (1990). Computation at the edge of chaos: phase transitions and emergent computation. *Physica D*, 42(1–3), 12–37. doi:10.1016/0167-2789(90)90064-V
18. Mitchell, M., Hraber, P. T. y Crutchfield, J. P. (1993). Revisiting the edge of chaos: evolving cellular automata to perform computations. *Complex Systems*, 7(2), 89–130. arXiv:adap-org/9303003
19. Friston, K. (2010). The free-energy principle: a unified brain theory? *Nature Reviews Neuroscience*, 11(2), 127–138. doi:10.1038/nrn2787
20. Hidalgo, C. A. y Hausmann, R. (2009). The building blocks of economic complexity. *PNAS*, 106(26), 10570–10575. doi:10.1073/pnas.0900943106
21. Dawkins, R. (1976). *The Selfish Gene*. Oxford: Oxford University Press. ISBN 0-19-857519-X
22. Broadbent, S. R. y Hammersley, J. M. (1957). Percolation processes I: crystals and mazes. *Proceedings of the Cambridge Philosophical Society*, 53(3), 629–641.
23. Granovetter, M. (1978). Threshold models of collective behavior. *American Journal of Sociology*, 83(6), 1420–1443. doi:10.1086/226707
24. Shannon, C. E. (1948). A mathematical theory of communication. *Bell System Technical Journal*, 27, 379–423, 623–656. doi:10.1002/j.1538-7305.1948.tb01338.x
25. Jaynes, E. T. (1957). Information theory and statistical mechanics. *Physical Review*, 106(4), 620–630. doi:10.1103/PhysRev.106.620

*Material suplementario: `sources/` (fuentes primarias y notas de trabajo) y el índice
conceptual `NUCLEO.md`; identificadores verificados en `sources/bibliografia.md`.*
