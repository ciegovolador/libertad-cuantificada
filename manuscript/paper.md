---
title: "La libertad como acoplamiento: teoría de campo, juego y una medida operativa de la libertad"
author: "Proyecto libertad"
date: "2 de julio de 2026"
lang: es
---

## Resumen

La teoría de campo de Kurt Lewin sostiene que la conducta es función conjunta de la
persona y su entorno, $B = f(P, E)$, pero deja "campo", "fuerza" y "barrera" como
nociones cualitativas. Este trabajo las vuelve precisas en dos niveles. En el nivel
**instantáneo**, la conducta es una subjetividad dividida por condiciones,
$(V\cdot N)/C$, que **se realiza como** un mecanismo de atención: la persona
y el entorno son dos matrices que se leen mutuamente y producen, en cada paso, un
vector de transformación. La vida es la secuencia de esos vectores, entre un token
de inicio (nacimiento) y uno de fin (muerte); el objetivo de cada jugador no es
ganar sino **seguir jugando**. En el nivel **dinámico**, cuando la meta se mueve y el
entorno responde al esfuerzo, aparece el **acoplamiento** $\gamma$ entre el esfuerzo
de la persona y la reacción del entorno, y definimos la **libertad** como el margen
$1-\gamma$. La definición es operativa —no se infiere por introspección, se mide
perturbando la propia conducta— y tiene un modelo concreto: los autómatas celulares,
donde el tablero es el entorno, un patrón es la persona y las reglas son el
acoplamiento.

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
se mueve (persecución y $\gamma$, §5); la definición de libertad y sus consecuencias
(§6); y un modelo concreto donde todo esto se ve correr —los autómatas celulares
(§7)—.

## 2. Del deseo a la conducta: $(V\cdot N)/C$ y la forma de atención

En su forma de origen, la libertad de un agente es su **subjetividad** dividida por
sus **condiciones**. La subjetividad es lo que las cosas valen para él según lo que
necesita —valores por necesidades, $S = V\cdot N$— de modo que

$$\text{libertad}_0 \;=\; \frac{S}{C} \;=\; \frac{V \cdot N}{C}.$$

Esta cantidad no es todavía la libertad madura de §6: es lo que, formalizada, produce
la **conducta**. Para verlo, recordemos el vocabulario de Lewin. El **espacio vital**
es la totalidad de la persona y su entorno tal como existen para ella ahora. El
principio de **contemporaneidad** afirma que la conducta presente depende sólo del
campo presente. Una **valencia** es el signo y la fuerza con que una región atrae o
repele; una **tensión**, un estado de necesidad que busca resolverse; una
**barrera**, una región que bloquea el paso; la **locomoción**, el desplazamiento por
el espacio vital.

Damos a cada término una forma mínima. Sea la persona un estado $p$ y el entorno un
conjunto de regiones $e_1,\dots,e_R$. La **necesidad** $N$ es lo que la persona
consulta, $Q = W_q\,p$; las **condiciones** $C$ son las claves del entorno, $K = W_k\,
e_i$; los **valores** $V$ son su contenido, $W_v\, e_i$. La **valencia** de la región
$i$ es la afinidad entre necesidad y condición,

$$\alpha_i = (W_q\, p)^{\top}(W_k\, e_i),$$

una forma bilineal: el mismo entorno con distinta persona da un campo distinto. La
contemporaneidad se impone con pesos que sólo ponderan lo presente, normalizados por
las condiciones que compiten,

$$w_i = \frac{\exp(\alpha_i/\sqrt{d})}{Z}, \qquad Z = \sum_j \exp(\alpha_j/\sqrt{d}),$$

y la conducta es la resolución de esas fuerzas —valores ponderados por la necesidad
filtrada por las condiciones, es decir $(V\cdot N)/C$ realizado—,

$$b = \sum_i w_i\, (W_v\, e_i), \qquad p_{t+1} = p_t + \eta\, b_t.$$

La conducta $b$ no es una etiqueta ni una elección discreta: es un **vector de
transformación** —el *output* del agente en cada paso, como el de un modelo de
lenguaje— que se aplica al estado (la locomoción es su efecto acumulado). Una
**tensión** es la distancia al estado-meta $p^\star$; una **barrera**, una región cuyo
peso $w_i$ se anula.

> **Nota de procedencia y notación.** La forma de esta sección es el mecanismo de
> *atención* de Vaswani et al. (2017): la valencia es $QK^{\top}$, los pesos son la
> función *softmax*, la conducta es la agregación por valores y la locomoción es la
> conexión residual. Con dos convenciones de notación, el eslogan $(V\cdot N)/C$ es una
> **identidad** con esta computación, no una analogía: el producto $V\cdot N$ denota la
> **agregación de los valores pesada por la afinidad necesidad–condición**, $S=\sum_i
> \exp(\langle N,C_i\rangle/\sqrt{d})\,V_i$, y la división $/C$ denota la **normalización**
> por la partición de esas mismas condiciones, $Z=\sum_j \exp(\langle N,C_j\rangle/\sqrt{d})$.
> Entonces $(V\cdot N)/C = S/Z = \operatorname{softmax}(QK^{\top}/\sqrt{d})\,V$ es exacta,
> con $Q=W_q\,p$ (necesidad $N$), $K=W_k\,e_i$ (condiciones $C$) y $V=W_v\,e_i$ (valores).
> Las condiciones $C$ intervienen **dos veces a través de un solo *softmax*** —en los pesos
> del numerador y, contraídas a escalar, en el denominador $Z(C)$—: son una sola cantidad
> leída de dos formas, no dos (lo que descarta la lectura ingenua $(V\cdot Q)/K$, además
> dimensionalmente incoherente). Esta misma computación admite tres lecturas equivalentes
> —como **atención**, como un **ciclo de codificación predictiva** (la necesidad $N$ es el
> prior y la conducta $b$ el posterior; Friston, 2010) y como un **promedio térmico** (la
> partición $Z$ es la función de partición y $\mathcal{F}=-\ln Z$ la energía libre)—; el
> Apéndice C las alinea término a término. Las equivalencias con la literatura están en el
> Apéndice A, y completas (con avisos de homónimos) en `sources/bibliografia.md`.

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
—cuánto conserva su estructura frente a la presión— y $\mu'$ a la **norma** del entorno
—cuánto conserva sus valencias: la cultura, lo instituido—. Así $B = f(P, E)$ se
realiza como una función sobre **dos matrices** que se autorregulan, cada una contra
una copia lenta de sí misma; $\lambda'$ y $\mu'$ fijan las escalas de tiempo del juego.
La cantidad que gobierna su desenlace es la que aparece al ponerlo en movimiento (§5).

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

## 5. Metas que se mueven: persecución y acoplamiento

Antes de que la meta se mueva ya hay un problema. Quien avanza hacia un destino cuya
distancia desconoce, con un recurso agotable, enfrenta un compromiso: ir rápido acorta
el tiempo pero puede dejarlo sin recurso. El consumo por unidad de avance tiene forma
de U —caro muy lento, caro muy rápido— con un mínimo de máxima economía en $v^\star =
(c/2k)^{1/3}$; con la distancia desconocida no hay óptimo calculable, sólo criterios.
Este es el fondo estático (desarrollado en `sources/`).

La estructura profunda aparece cuando la meta se mueve *y responde* —cuando la meta es
el entorno de §3 jugando su propio juego—. Entonces el problema es una **persecución**. Se trabaja con la **brecha** $s(t)$ —la distancia a la meta— y no con
la posición. Si $v$ es el esfuerzo propio y $u$ el de la meta,

$$\dot{s} = u - v.$$

Lo desconocido es la **curva de reacción** $u = u(v)$: cómo cambia la meta según el
esfuerzo propio. De ella derivan la **tasa de cierre** $r(v) = v - u(v)$ —con $\dot s
= -r$— y el **acoplamiento**

$$\gamma(v) := \frac{du}{dv}, \qquad \frac{dr}{dv} = 1 - \gamma(v).$$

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
esfuerzo es la curva de reacción $u(v)$ de §5. El acoplamiento $\gamma = du/dv$ es la
ganancia con que el entorno responde a lo que la persona hace. Sobre esa cantidad:

> **Definición (libertad-de-meta).** La libertad de una persona respecto de una meta, en un
> campo dado, es el margen
> $$\mathcal{L}(v) := \frac{dr}{dv} = 1 - \gamma(v),$$
> el progreso neto que compra cada unidad de esfuerzo. La persona es **libre**
> respecto de esa meta cuando $\gamma < 1$; el grado de libertad es la magnitud de
> $1-\gamma$.

Ésta es la **libertad-de-meta**: la primera de **dos** libertades. Mide si uno puede *cambiar
el mundo* (cerrar la brecha). La segunda —la **libertad-de-continuación**, si uno puede
*seguir siendo uno mismo* sin disolverse en el campo— aparece al cerrar la sección, y no debe
confundirse con ésta: viven en umbrales distintos (aviso más abajo).

La tricotomía se vuelve una taxonomía de campos: **libres** ($\gamma<1$), **de cinta**
($\gamma=1$, libertad-**de-meta** nula) y **cautivos** ($\gamma>1$, libertad negativa: el
esfuerzo se vuelve en contra). Cuatro consecuencias la precisan.

**La libertad no se siente; se mide.** A esfuerzo *constante* uno observa $\dot s =
u(v)-v$ —el *valor* de la reacción en un punto— pero nada de su *pendiente* $\gamma$;
una persecución a velocidad fija no puede distinguir Zenón de Reina Roja. La libertad
no es introspectable desde una conducta invariante: de ahí la ilusión de sentirse
atrapado siendo libre, y su recíproca.

**El test operativo.** Para conocer $\gamma$ hay que *variar* el esfuerzo (excitación
persistente). Con dos niveles,

$$\hat{\gamma} = 1 + \frac{\Delta \dot s}{\Delta v}:$$

si al acelerar la brecha cierra más rápido ($\Delta\dot s<0$), $\hat\gamma<1$, campo
libre; si no cambia, filo; si cierra más lento o se abre, $\hat\gamma>1$, campo cautivo
—conviene dejar de empujar y cambiar el juego—. Con ruido se contrasta $H_0:\gamma\ge1$
con un test secuencial (Wald, 1945).

**Conocer la propia libertad cuesta.** Cada sondeo —desviar el esfuerzo de la
persecución codiciosa para medir la respuesta— gasta progreso a cambio de información.
Es control dual (Feldbaum, 1960–1961): medir la libertad tiene precio.

**La barrera es dinámica.** $\gamma > 1$ no está en el espacio vital —no hay región
bloqueada— sino en el **acoplamiento**: el campo cancela el esfuerzo sin ningún muro.

Estas cuatro afirmaciones tienen una versión al nivel de los **dos jugadores** de §3,
donde los estados son matrices y sus transiciones, transformaciones. Un caso **ideal** las
ilumina: cuando la persona es un **autovector del entorno**,
$$E\,p = \lambda\, p,$$
el entorno la devuelve *en su misma dirección*, escalada por $\lambda$, y el **autovalor
$\lambda$ es su identidad $\lambda'$** (aquí coinciden: $\lambda' = \lambda$) —cuánto el campo la preserva—. Como esa dirección invariante es
un modo del propio entorno, en ese límite *la identidad de la persona es la identidad del
entorno*: uno es un modo de su mundo. El módulo de $\lambda$ nombra los regímenes: con
$|\lambda|<1$ el entorno **absorbe** a la persona (**socialización**); con $|\lambda|>1$ la
**amplifica** (**liderazgo**; sin acotar, escala sin freno: Reina Roja, con el umbral de la
telaraña de Kaldor, 1934, la carrera de Richardson, 1960, y la Reina Roja de Van Valen,
1973, y Dawkins–Krebs, 1979); y con $|\lambda|=1$ la **preserva**: un **equilibrio
dinámico** sostenido, el cuasi-equilibrio estacionario de Lewin, el filo donde puede
**seguir jugando** siendo ella misma.

Pero ese encaje perfecto es **raro**: casi ninguna persona es un autovector de su entorno.
En general el campo la **transforma** —la rota, la mezcla—, y la identidad no está dada: se
**defiende**. El juego de auto-destilación de §3 es justamente ese trabajo —sostener una
dirección propia frente a un entorno que tiende a arrastrarla hacia su modo dominante—, y
$\lambda'$ es entonces la rigidez de esa defensa, no un hecho espectral. El autovalor nombra
el límite; la **libertad-de-continuación** —la segunda libertad— es cuánto esa defensa se
sostiene, y es **máxima** justo en el filo $|\lambda|=1$.

Aquí está la distinción que hay que no confundir. Los dos regímenes marginales llevan un "uno",
pero son de **libertades distintas**: el umbral $\gamma=1$ (cinta) es libertad-**de-meta**
*nula* —el esfuerzo ya no cierra la brecha—, mientras que el umbral $|\lambda|=1$ (filo) es
libertad-**de-continuación** *máxima* —la persona se preserva y puede seguir jugando—. Una mide
**cambiar el mundo** ($1-\gamma$, la ruta de acción); la otra, **seguir siendo uno mismo**
($|\lambda|$, la ruta de percepción del Apéndice C). Son las dos caras de la libertad, y el
Apéndice C muestra que corresponden a las dos rutas con que un agente cierra su error.

Los dos puntos especiales, $0$ y $1$, completan el cuadro —y muestran que las dos libertades no
son simétricas—:

| valor | $\gamma$ (libertad-de-meta $=1-\gamma$) | $|\lambda|$ (libertad-de-continuación, **máxima en $|\lambda|=1$**) |
|---|---|---|
| $=1$ | cinta: libertad-de-meta **nula** (el esfuerzo no cierra la brecha) | filo: continuación **máxima** (la persona se preserva) |
| $=0$ | entorno inerte: libertad-de-meta **máxima** ($1-\gamma=1$); con $\gamma<0$ el campo *ayuda* | aniquilación ($E\,p=0$): continuación **nula**, un $\langle/s\rangle$ por absorción total |

La asimetría es estructural: $\gamma$ mide **resistencia** —su punto neutro es $0$ (nada de
resistencia = libre)— y la libertad es un **margen** $1-\gamma$ con cruce en $\gamma=1$; en
cambio $|\lambda|$ mide **preservación** —su punto neutro es $1$ (identidad intacta)— y la
libertad es un **filo** con muerte a ambos lados: $|\lambda|=0$ (disolución) y $|\lambda|\to\infty$
(explosión) son **los dos** un $\langle/s\rangle$, y sólo $|\lambda|=1$ es vida.

## 7. Un ejemplo concreto: autómatas celulares

Todo lo anterior tiene un modelo donde se lo ve correr. En un autómata celular el
**tablero** es el entorno $E$, un **subconjunto de celdas** —un patrón— es la persona
$P$, y las **reglas** de actualización son la interacción, el acoplamiento.

En el *Game of Life* de Conway (Gardner, 1970) toda la dinámica emerge de reglas
locales de nacimiento, supervivencia y muerte. Un **glider** que se desplaza por el
tablero es **locomoción** pura; un *still life* (un bloque) es un punto fijo, $b\to 0$;
un **oscilador** es un autovector, un modo periódico; un **cañón de gliders** genera
estructura sin fin —es un juego infinito, difiere $\langle/s\rangle$—; una semilla es
$\langle s\rangle$ y un patrón que se extingue es $\langle/s\rangle$. Wolfram (1984,
2002) clasificó el comportamiento de estos sistemas en **cuatro clases** que **se alinean
con** nuestros regímenes, leídas por el signo del exponente de Lyapunov máximo $\Lambda$:
la Clase 1 se apaga (un $\langle/s\rangle$ trivial) y la Clase 2 es fija o periódica
—ambas con $\Lambda\le 0$, orden—; la Clase 3 es caótica ($\Lambda>0$, fuga); y la
Clase 4 —estructuras complejas que interactúan, como la regla 110, que es Turing-completa
(Cook, 2004)— se ubica **cerca del borde del caos** ($\Lambda\approx 0$), la hipótesis de
Langton (1990) sobre el filo donde la computación es más rica. Es una alineación
heurística, no una equivalencia: las clases son una taxonomía cualitativa y el borde del
caos es una conjetura discutida; el Apéndice B da el objeto formal correcto ($\Lambda$, no
el radio espectral $\rho$), sus límites, y una lectura complementaria de estos tableros
como inmersiones de vecindad (*t-SNE*) del espacio de alta dimensión de §2–§3.

El ejemplo cierra el argumento con una pieza inesperada. Wolfram llama
**irreducibilidad computacional** al hecho de que, para saber qué hará un sistema así,
no hay atajo: hay que *correrlo*. Es exactamente nuestra **no-introspección**: no se
puede diagnosticar el régimen mirando el estado; hay que perturbar y observar la
respuesta. La afirmación central de este trabajo —la libertad se mide, no se siente—
recibe aquí un respaldo independiente.

## 8. Alcance y conclusión

La medida es **local y relativa**: $\gamma$ se define respecto de una meta y un campo, y
$\mathcal{L}=1-\gamma$ es la derivada de la tasa de cierre en un punto de operación;
nada obliga a que $\gamma$ sea constante. No es una medida global ni lleva carga moral:
un campo puede ser liberador para una meta y cautivo para otra. Tampoco afirma que toda
situación humana se reduzca a una brecha escalar; $s$ y $v$ son la forma más simple
donde la definición se ve con nitidez, y el juego de dos matrices de §3 es su
generalización natural.

Con esas salvedades, la conclusión es una sola frase. Libre no es quien no tiene
barreras, sino aquel cuyo esfuerzo no es cancelado por el campo —quien puede seguir
jugando—; y como eso no se percibe desde adentro, saberlo exige perturbarse y mirar la
respuesta.

## Apéndice A. Símbolos y equivalencias

Un símbolo, un significado. La columna derecha da el equivalente en la literatura,
para que cada término sea rastreable; la concordancia completa, con los avisos de
homónimos, está en `sources/bibliografia.md`.

| Símbolo | Significado | Equivalente en la literatura |
|---|---|---|
| $p,\ E,\ e_i$ | persona / entorno / región | *life space*, $B=f(P,E)$ (Lewin) |
| $N \to Q$ | necesidad (lo que se consulta) | *query* $Q$ (Vaswani) |
| $C \to K$ | condiciones (claves) | *keys* $K$ (Vaswani) |
| $V$ | valores | *values* $V$ (Vaswani) |
| $\alpha$ | valencia (afinidad $QK^{\top}$) | *valence* (Lewin) |
| $b$ | conducta = vector de transformación | *output* / conexión residual (Vaswani) |
| $Z,\ \mathcal{F}$ | partición del *softmax* / energía libre $\mathcal{F}=-\ln Z$ | *partition function* / *free energy* (física estadística; Friston 2010) · ⚠ $\mathcal{F}\neq F$ (combustible) ni $\Phi$ (potencial) |
| $H$ | entropía de Shannon de la conducta, $-\sum_i w_i\ln w_i$ | *entropy* (Shannon 1948); $\mathcal{F}=\langle E\rangle-H$ con $E_i=-\alpha_i/\sqrt d$ (Jaynes 1957) · ⚠ entropía ≠ complejidad |
| $\langle s\rangle,\ \langle/s\rangle$ | nacimiento / muerte (tokens) | juego finito / infinito (Carse) |
| $\lambda',\ \mu'$ | identidad / norma (conceptos) | el autovalor es $\lambda$; en el límite ideal $\lambda'=\lambda$ |
| $s,\ u,\ v$ | brecha / esfuerzo meta / esfuerzo propio | persecución (Isaacs) |
| $\gamma = du/dv$ | acoplamiento (antes $\beta$) | ⚠ no la $\beta$ de Richardson (fatiga) ni la de Wald (error II); ≈ coef. de reacción $k,l$ (Richardson), pendientes oferta/demanda (Kaldor) |
| $\mathcal{L} = 1-\gamma$ | libertad | — |
| $\rho$ | radio espectral del mapa acoplado **linealizado** (nivel operador, §6) | régimenes por $|\lambda|$ |
| $\Lambda$ | exponente de Lyapunov máximo (régimen **no lineal**, p. ej. autómatas celulares) | signo de $\Lambda$ ↔ clases de Wolfram (Apéndice B) |

## Apéndice B. Autómatas celulares: régimen dinámico, borde del caos y la lectura *t-SNE*

La §7 usa los autómatas celulares como modelo visible. Aquí se precisa en qué sentido las
cuatro clases "se alinean" con nuestros regímenes, y por qué la alineación es una analogía
y no una igualdad.

**El objeto correcto es $\Lambda$, no $\rho$.** Un autómata celular es un mapa **no lineal**
sobre secuencias de símbolos: salvo las reglas *aditivas* (90, 150, linealizables sobre
$\mathrm{GF}(2)$), no existe un operador lineal cuyo radio espectral $\rho$ gobierne la
dinámica, y para las reglas interesantes (30, 110) $\rho$ carece de referente. La cantidad
que sí ordena las clases es el **exponente de Lyapunov máximo** $\Lambda$ (Wolfram, 1984):
$\Lambda<0$ orden (Clases 1–2), $\Lambda>0$ caos (Clase 3), $\Lambda\approx 0$ marginal
(Clase 4). El radio espectral $\rho$ y los autovalores $|\lambda|$ quedan reservados para el
**nivel de operador lineal** de §6 —el mapa acoplado linealizado localmente (Jacobiano)—,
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
cualquier medida de marginalidad dinámica. Por eso §7 enuncia la correspondencia como
alineación heurística.

**El único puente riguroso $\gamma\leftrightarrow\lambda$ es el caso lineal.** Cuando la
reacción del entorno es lineal y bilateral (Richardson, 1960; telaraña de Kaldor, 1934), las
pendientes de reacción **son** los autovalores del sistema acoplado, y el umbral
"pendiente $=1$" es un autovalor cruzando el círculo unidad. Los tres "unos" del argumento
—la diagonal de $45^\circ$ ($\gamma=1$, **escalar**), el círculo unidad ($|\lambda|=1$,
**operador lineal**) y $\Lambda=0$ (**flujo no lineal**)— son **la misma frontera crítica
—entre contraerse y expandirse— descrita a tres escalas crecientes**: cada una generaliza a
la anterior (el escalar es el caso 1-D; $|\lambda|$ lo lleva a muchas direcciones de un
operador; $\Lambda$ lo lleva al régimen no lineal, vía Jacobiano $\to$ SVD $\to$ Lyapunov).
El caso lineal las colapsa exactamente; en general se usa el objeto propio de cada escala.

**Una lectura complementaria: el tablero como *t-SNE*.** Hay otra forma de ver un tablero de
Conway: como una **inmersión de vecindad** —en el espíritu de *t-SNE* (van der Maaten y
Hinton, 2008)— del espacio de estados de alta dimensión de §2–§3. En la teoría, persona y
entorno son vectores y matrices en un espacio de *embeddings* de muchas dimensiones; el
tablero bidimensional es una proyección en la que lo que se conserva es la **estructura local
de vecindad**, igual que *t-SNE* lleva datos de alta dimensión a dos dimensiones preservando
quién está cerca de quién. La regla local del autómata (el vecindario de Moore) es el análogo
*dinámico* de esa preservación de vecindades, y las estructuras emergentes —gliders,
osciladores— son los "clusters" visibles de la inmersión. Es una **metáfora de
visualización**, no un mecanismo: *t-SNE* es una inmersión estática, no invertible y ajustada
a una pérdida concreta, mientras que el autómata es una regla que evoluciona; la analogía es
sobre la **localidad**, no sobre el procedimiento. Su valor es intuitivo —sugiere que los
patrones planos que llamamos "vida" son la sombra de baja dimensión de una dinámica acoplada
que habita el espacio de alta dimensión—.

## Apéndice C. Tres lecturas de la misma computación

La conducta de §2 es un solo objeto —el eslogan de campo $(V\cdot N)/C$— con **tres**
relecturas equivalentes. La identidad
$(V\cdot N)/C = S/Z = \operatorname{softmax}(QK^{\top}/\sqrt d)\,V$ se lee, término a término,
como atención, como un ciclo de codificación predictiva y como un promedio térmico (la primera
columna es el objeto de campo; las otras tres, sus lecturas):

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
una media posterior y un promedio térmico, y $\mathcal{F}=-\ln Z$ **es** la energía libre. La
columna predictiva es la lectura del **caso base** —la atención como un ciclo de percepción—:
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
es "más libre": la libertad-continuación está en el filo, no en el caos.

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

**Ninguna ruta es un escape libre**, y ahí está la clave: el entorno alcanza a $C$
**reaccionando** (el acoplamiento $\gamma$) y alcanza a $S$ **por transmisión cultural** —la
cultura, la norma $\mu'$, se instala como priors y compite con la identidad $\lambda'$—. Por
eso hay **dos libertades** (§6): la de-meta $1-\gamma$ (¿puedo cambiar el mundo?) y la de
continuación $|\lambda|$ (¿puedo cambiarme sin disolverme en la cultura?). En el símil de un
modelo de lenguaje, la ruta de acción vive en los **tokens / el contexto** (rápido) y la de
percepción en los **parámetros / los pesos** (lento: el aprendizaje que la cultura imprime).
La complejidad que importa en ambos términos es **combinatoria**: nace de **cómo se combinan**
los elementos —necesidades, valores, condiciones—, no de cuántos hay. Es la complejidad
económica de Hidalgo–Hausmann (2009) —un país es rico según cómo combina sus capacidades— y el
principio de Wolfram y Conway —reglas simples que se combinan generan comportamientos
complejos (§7)—, aplicado también a la subjetividad $S$ (los modos de valorar y necesitar). Y
como en la **percolación** (Broadbent y Hammersley, 1957), un solo elemento nuevo —un meme, un
token, una capacidad— puede cruzar un **umbral crítico** y reorganizar el sistema de golpe: es
el **insight** del lado de $S$, o el **tipping point** del lado de $C$ (Granovetter, 1978).
Es un fenómeno de **umbral** análogo —no idéntico— al borde del caos y al umbral a tres escalas
del Apéndice B: son criticidades de distinto tipo (conectividad de una red vs marginalidad
dinámica), hermanadas por la forma "una perturbación pequeña reorganiza el todo". Es la vieja
distinción entre cambiar el mundo y cambiarse a uno mismo —y la de Lewin entre intervenir
sobre $E$ o sobre $P$—, ahora con un acoplamiento en cada término.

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
19. van der Maaten, L. y Hinton, G. (2008). Visualizing data using t-SNE. *Journal of Machine Learning Research*, 9, 2579–2605.
20. Friston, K. (2010). The free-energy principle: a unified brain theory? *Nature Reviews Neuroscience*, 11(2), 127–138. doi:10.1038/nrn2787
21. Hidalgo, C. A. y Hausmann, R. (2009). The building blocks of economic complexity. *PNAS*, 106(26), 10570–10575. doi:10.1073/pnas.0900943106
22. Dawkins, R. (1976). *The Selfish Gene*. Oxford: Oxford University Press. ISBN 0-19-857519-X
23. Broadbent, S. R. y Hammersley, J. M. (1957). Percolation processes I: crystals and mazes. *Proceedings of the Cambridge Philosophical Society*, 53(3), 629–641.
24. Granovetter, M. (1978). Threshold models of collective behavior. *American Journal of Sociology*, 83(6), 1420–1443. doi:10.1086/226707
25. Shannon, C. E. (1948). A mathematical theory of communication. *Bell System Technical Journal*, 27, 379–423, 623–656. doi:10.1002/j.1538-7305.1948.tb01338.x
26. Jaynes, E. T. (1957). Information theory and statistical mechanics. *Physical Review*, 106(4), 620–630. doi:10.1103/PhysRev.106.620

*Fuentes primarias del proyecto: `sources/` (conversaciones de trabajo) y el índice
conceptual `NUCLEO.md`; identificadores verificados en `sources/bibliografia.md`.*
