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
$(V\cdot N)/C$, que se realiza exactamente como un mecanismo de atención: la persona
y el entorno son dos matrices que se leen mutuamente y producen, en cada paso, un
vector de transformación. La vida es la secuencia de esos vectores, entre un token
de inicio (nacimiento) y uno de fin (muerte); el objetivo de cada jugador no es
ganar sino **seguir jugando**. En el nivel **dinámico**, cuando la meta se mueve y el
entorno responde al esfuerzo, aparece el **acoplamiento** $\beta$ entre el esfuerzo
de la persona y la reacción del entorno, y definimos la **libertad** como el margen
$1-\beta$. La definición es operativa —no se infiere por introspección, se mide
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
respuesta se resume en un número, el acoplamiento $\beta$, y la libertad resulta ser
$1-\beta$. El argumento se construye por capas: de dónde sale la conducta ($(V\cdot
N)/C$ y la atención, §2); que la persona y el entorno son **dos jugadores** (§3); que
la vida es una **secuencia** cuyo fin es seguir jugando (§4); qué pasa cuando la meta
se mueve (persecución y $\beta$, §5); la definición de libertad y sus consecuencias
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
> conexión residual. Las equivalencias con la literatura ($N\equiv Q$, $C\equiv K$,
> $V\equiv V$; y avisos como que $\beta$ aquí no es la $\beta$ de Richardson ni la de
> Wald) se llevan en `sources/bibliografia.md`.

## 3. Dos jugadores: la persona y el entorno

Falta lo esencial: **el entorno no es pasivo**. La misma forma de §2 lo modela —tiene
sus propios valores, necesidades y condiciones, y por tanto su propia conducta— y en
un grupo, una institución o una relación reorganiza sus valencias en respuesta a cómo
se mueve la persona, arrastrando sus atractores $e^\star$. Es un segundo jugador. Puede
leerse a $P$ como el agente consciente —la necesidad que consulta— y a $E$ como el
campo o el **inconsciente**, que también quiere y responde.

Cada jugador tiene una inercia. Llamamos $\lambda$ a la **identidad** de la persona
—cuánto conserva su estructura frente a la presión— y $\mu$ a la **norma** del entorno
—cuánto conserva sus valencias: la cultura, lo instituido—. Así $B = f(P, E)$ se
realiza como una función sobre **dos matrices** que se autorregulan, cada una contra
una copia lenta de sí misma; $\lambda$ y $\mu$ fijan las escalas de tiempo del juego.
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

La estructura profunda aparece cuando la meta se mueve *y responde*. Entonces es una
**persecución**. Se trabaja con la **brecha** $s(t)$ —la distancia a la meta— y no con
la posición. Si $v$ es el esfuerzo propio y $u$ el de la meta,

$$\dot{s} = u - v.$$

Lo desconocido es la **curva de reacción** $u = u(v)$: cómo cambia la meta según el
esfuerzo propio. De ella derivan la **tasa de cierre** $r(v) = v - u(v)$ —con $\dot s
= -r$— y el **acoplamiento**

$$\beta(v) := \frac{du}{dv}, \qquad \frac{dr}{dv} = 1 - \beta(v).$$

La **alcanzabilidad** exige que exista un esfuerzo con $v > u(v)$: la curva de reacción
debe cruzar por debajo de la diagonal de $45^\circ$. Pero la pregunta operativa no es
sólo si se puede alcanzar, sino qué pasa cuando uno **empuja más fuerte**, y eso lo
decide el signo de $1-\beta$ (Figura 1):

| Régimen | Condición | Al acelerar | Lectura |
|---|---|---|---|
| Zenón | $\beta < 1$ | la brecha cierra más rápido | alcanzable (se *siente* asintótico, es finito) |
| Cinta | $\beta = 1$ | no cambia nada | filo de cuchillo |
| Reina Roja | $\beta > 1$ | cierra más lento o se abre | empujar es contraproducente |

Las tres tienen una imagen. **Zenón**: Aquiles y la tortuga —parece que se escapa por
un pelo, pero se la alcanza porque los pasos se achican—. **Cinta**: una escalera
mecánica que baja mientras uno sube al mismo paso. **Reina Roja**: cuanto más se
corre, más corre el otro; hay que "correr para quedarse en el mismo lugar". La
persecución a igual velocidad —el "león y el hombre" de Besicovitch— es la frontera
$\beta = 1$.

![**Figura 1. La tricotomía del acoplamiento.** Curva de reacción $u(v)$ de la meta frente a la diagonal $u=v$ (línea punteada). Donde la curva queda por debajo de la diagonal, $v>u$ y la brecha se cierra (región alcanzable). La pendiente de la curva es $\beta$: menor que 1 (Zenón, libre), igual a 1 (cinta, filo) o mayor que 1 (Reina Roja, cautivo). El signo de $1-\beta$ —no la posición de la curva— decide qué pasa al acelerar.](../artifacts/fig1_tricotomia.png){width=78%}

## 6. La libertad como acoplamiento

Las capas se juntan aquí. En el campo de §2–§3 la persona empuja hacia su meta; el
entorno, segundo jugador, contra-adapta sus valencias, y ese arrastre en respuesta al
esfuerzo es la curva de reacción $u(v)$ de §5. El acoplamiento $\beta = du/dv$ es la
ganancia con que el entorno responde a lo que la persona hace. Sobre esa cantidad:

> **Definición (libertad).** La libertad de una persona respecto de una meta, en un
> campo dado, es el margen
> $$\mathcal{L}(v) := \frac{dr}{dv} = 1 - \beta(v),$$
> el progreso neto que compra cada unidad de esfuerzo. La persona es **libre**
> respecto de esa meta cuando $\beta < 1$; el grado de libertad es la magnitud de
> $1-\beta$.

La tricotomía se vuelve una taxonomía de campos: **libres** ($\beta<1$), **de cinta**
($\beta=1$, libertad nula) y **cautivos** ($\beta>1$, libertad negativa: el esfuerzo
se vuelve en contra). Cuatro consecuencias la precisan.

**La libertad no se siente; se mide.** A esfuerzo *constante* uno observa $\dot s =
u(v)-v$ —el *valor* de la reacción en un punto— pero nada de su *pendiente* $\beta$;
una persecución a velocidad fija no puede distinguir Zenón de Reina Roja. La libertad
no es introspectable desde una conducta invariante: de ahí la ilusión de sentirse
atrapado siendo libre, y su recíproca.

**El test operativo.** Para conocer $\beta$ hay que *variar* el esfuerzo (excitación
persistente). Con dos niveles,

$$\hat{\beta} = 1 + \frac{\Delta \dot s}{\Delta v}:$$

si al acelerar la brecha cierra más rápido ($\Delta\dot s<0$), $\hat\beta<1$, campo
libre; si no cambia, filo; si cierra más lento o se abre, $\hat\beta>1$, campo cautivo
—conviene dejar de empujar y cambiar el juego—. Con ruido se contrasta $H_0:\beta\ge1$
con un test secuencial (Wald, 1945).

**Conocer la propia libertad cuesta.** Cada sondeo —desviar el esfuerzo de la
persecución codiciosa para medir la respuesta— gasta progreso a cambio de información.
Es control dual (Feldbaum, 1960–1961): medir la libertad tiene precio.

**La barrera es dinámica.** $\beta > 1$ no está en el espacio vital —no hay región
bloqueada— sino en el **acoplamiento**: el campo cancela el esfuerzo sin ningún muro.

Estas cuatro afirmaciones tienen una versión al nivel de los **dos jugadores** de §3.
Allí los estados son matrices y sus transiciones, transformaciones; el régimen del
juego lo da el **espectro** del mapa acoplado (los autovalores del Jacobiano en el
punto fijo; el radio espectral $\rho$), que generaliza el margen escalar $1-\beta$
—las inercias $\lambda,\mu$ no son autovalores—. Cuando el mapa **contrae**
($\rho<1$), la conducta neta $b_t\to 0$: un **equilibrio dinámico**, el
cuasi-equilibrio estacionario de Lewin. Cuando **expande** ($\rho>1$), el feedback se
potencia: fuga o escalada (Reina Roja; Richardson, 1960; el umbral es el mismo de la
telaraña de Kaldor, 1934, y de la Reina Roja de Van Valen, 1973, y Dawkins–Krebs,
1979). Los **autovectores** son los modos que ni la persona ni el entorno cancelan.
De ahí los desenlaces: si la identidad supera a la norma ($\lambda \gg \mu$) el campo
se pliega al individuo —**liderazgo**—; si la norma supera a la identidad ($\mu \gg
\lambda$) el individuo se pliega al campo —**socialización**, $\beta$ alto—; en el
medio, coexistencia. En el vocabulario de §4: **libre es poder seguir jugando** —el
margen $1-\beta$ que deja continuar la secuencia—; cautivo es que el campo empuje tu
$\langle/s\rangle$.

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
2002) clasificó el comportamiento de estos sistemas en **cuatro clases** que reproducen
nuestros regímenes: la Clase 1 se apaga (un $\langle/s\rangle$ trivial); la Clase 2 es
fija o periódica (contractiva, $\rho<1$); la Clase 3 es caótica (expansiva, $\rho>1$);
y la Clase 4 —estructuras complejas que interactúan, como la regla 110, que es
Turing-completa (Cook, 2004)— es el **filo del caos**, el régimen del juego infinito
donde la libertad es más rica.

El ejemplo cierra el argumento con una pieza inesperada. Wolfram llama
**irreducibilidad computacional** al hecho de que, para saber qué hará un sistema así,
no hay atajo: hay que *correrlo*. Es exactamente nuestra **no-introspección**: no se
puede diagnosticar el régimen mirando el estado; hay que perturbar y observar la
respuesta. La afirmación central de este trabajo —la libertad se mide, no se siente—
recibe aquí un respaldo independiente.

## 8. Alcance y conclusión

La medida es **local y relativa**: $\beta$ se define respecto de una meta y un campo, y
$\mathcal{L}=1-\beta$ es la derivada de la tasa de cierre en un punto de operación;
nada obliga a que $\beta$ sea constante. No es una medida global ni lleva carga moral:
un campo puede ser liberador para una meta y cautivo para otra. Tampoco afirma que toda
situación humana se reduzca a una brecha escalar; $s$ y $v$ son la forma más simple
donde la definición se ve con nitidez, y el juego de dos matrices de §3 es su
generalización natural.

Con esas salvedades, la conclusión es una sola frase. Libre no es quien no tiene
barreras, sino aquel cuyo esfuerzo no es cancelado por el campo —quien puede seguir
jugando—; y como eso no se percibe desde adentro, saberlo exige perturbarse y mirar la
respuesta.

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

*Fuentes primarias del proyecto: `sources/` (conversaciones de trabajo) y el índice
conceptual `NUCLEO.md`; identificadores verificados en `sources/bibliografia.md`.*
