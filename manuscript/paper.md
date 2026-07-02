---
title: "La libertad como acoplamiento: la teoría de campo de Lewin y una medida operativa de la libertad"
author: "Proyecto libertad"
date: "2 de julio de 2026"
lang: es
---

## Resumen

La teoría de campo de Kurt Lewin sostiene que la conducta es función conjunta de la
persona y su entorno, $B = f(P, E)$, pero deja "campo", "fuerza" y "barrera" como
nociones cualitativas. Este trabajo hace dos cosas. Primero formaliza el campo como un
sistema mínimo de afinidades persona–región que se resuelven, en cada instante, en un
desplazamiento: una versión precisa del *espacio vital*. Segundo, al volver dinámico ese
campo —cuando la meta se mueve y el entorno responde al esfuerzo— aparece una cantidad
que hasta aquí faltaba: el **acoplamiento** $\beta$ entre el esfuerzo de la persona y la
reacción del entorno. Proponemos definir la **libertad** de una persona respecto de una
meta como el margen $1-\beta$. La definición es operativa: no se infiere por introspección,
se mide perturbando la propia conducta. Los dos hilos —campo estático y persecución
dinámica— se presentan en orden para que la definición final se lea como su consecuencia
natural.

---

## 1. Introducción

¿Puede definirse la libertad con precisión, y no sólo invocarse? La palabra suele usarse
como ausencia de obstáculos: soy libre si nada me lo impide. Esa lectura es estática y
engañosa, porque hay situaciones sin ningún muro visible en las que todo esfuerzo se
cancela igual, y situaciones que se *sienten* sin salida y sin embargo ceden.

La tesis de este trabajo es que la libertad se deja medir cuando se la piensa dentro de un
campo lewiniano hecho dinámico. En un campo así, lo que decide si una meta es alcanzable
no es la distancia ni la presencia de barreras, sino **cómo responde el entorno cuando uno
empuja**. Esa respuesta se resume en un solo número, el acoplamiento $\beta$, y la libertad
resulta ser $1-\beta$. El resto del artículo construye esa afirmación en tres pasos:
formaliza el campo estático (§2), lo pone en movimiento como problema de persecución (§3)
y define la libertad sobre la cantidad que emerge de ese movimiento (§4).

## 2. El campo de Lewin, formalizado

Lewin describe la conducta con un pequeño vocabulario. El **espacio vital** es la totalidad
de la persona y su entorno tal como existe para ella en un momento dado. El principio de
**contemporaneidad** afirma que la conducta presente depende sólo del campo presente, no del
pasado ni del futuro como tales. Una **valencia** es el signo y la fuerza con que una región
del entorno atrae o repele. Una **tensión** es un estado de necesidad que busca resolverse.
Una **barrera** es una región que bloquea el paso. La **locomoción** es el desplazamiento de
la persona por el espacio vital. Damos a cada término una forma mínima.

Sea la persona un estado $p \in \mathbb{R}^{n}$ y el entorno un conjunto de $s$ regiones
$e_1, \dots, e_s \in \mathbb{R}^{n}$. La persona proyecta lo que busca y el entorno proyecta
lo que ofrece mediante tres aplicaciones lineales $W_q, W_k, W_v$. La **valencia** de la
región $i$ es la afinidad entre ambas proyecciones,

$$\alpha_i = (W_q\, p)^{\top} (W_k\, e_i),$$

una forma bilineal: el mismo entorno con distinta persona da un campo distinto —la
subjetividad del campo es una propiedad de la fórmula, no un agregado. La contemporaneidad
se impone con un peso no negativo por región que sólo pondera lo psicológicamente presente
y suma uno,

$$w_i = \frac{\exp(\alpha_i/\sqrt{d})}{\sum_{j} \exp(\alpha_j/\sqrt{d})}, \qquad \sum_i w_i = 1.$$

La **conducta** es la resolución de esas fuerzas en un único vector,

$$b = \sum_{i} w_i\, (W_v\, e_i),$$

y la **locomoción** es su efecto acumulado sobre el estado,

$$p_{t+1} = p_t + \eta\, b_t.$$

La conducta $b$ no es una etiqueta ni una elección discreta: es un desplazamiento en el
espacio vital. Una **tensión** es la distancia entre el estado actual y una región-meta
$g(p)$ que la persona busca reducir; una **barrera** es una región cuyo peso $w_i$ se anula
—inaccesible aunque esté cerca. Este es el campo estático: dado $E$, la persona lee sus
valencias, resuelve sus fuerzas y se mueve.

Falta lo esencial. **El entorno no es pasivo.** En un grupo, una institución o una relación,
el entorno reorganiza sus valencias en respuesta a cómo se mueve la persona: es un segundo
jugador. Cada lado tiene una inercia. Llamamos $\lambda$ a la rigidez de la persona —cuánto
conserva su estructura frente a la presión, es decir su identidad— y $\mu$ a la rigidez del
entorno —cuánto conserva sus valencias, es decir la norma o la cultura. Un campo lewiniano
completo es este juego de dos partes con dos inercias. La cantidad que gobierna su desenlace
es la que aparece al ponerlo en movimiento.

> **Nota de procedencia.** La forma de §2 es el mapeo, desarrollado en
> `sources/lewin-former-session.md`, entre la teoría de campo y el mecanismo de *atención*
> de Vaswani et al. (2017): la valencia bilineal es $QK^{\top}$, los pesos son la función
> *softmax* (contemporaneidad), la conducta es la agregación por valores y la locomoción es
> la conexión residual. El juego con inercias $\lambda, \mu$ corresponde a dos redes
> adversariales que se autodestilan. Aquí sólo usamos su forma matemática.

## 3. Metas que se mueven: la persecución

Antes de que la meta se mueva ya hay un problema. Quien viaja hacia un destino cuya
distancia desconoce, con un recurso agotable (combustible, tiempo, energía), enfrenta un
compromiso: ir rápido acorta el tiempo pero puede dejarlo sin recurso antes de llegar. El
consumo por unidad de avance tiene forma de U —caro si se va muy lento, caro si se va muy
rápido— con un mínimo de máxima economía en $v^\star = (c/2b)^{1/3}$. Con la distancia
desconocida no hay óptimo calculable: sólo criterios (garantizar el peor caso, acotar la
probabilidad de no llegar, o adaptarse con información en camino). Este es el fondo estático,
y su desarrollo está en `sources/problema-persecucion-destino-movil.md`.

La estructura profunda aparece cuando la meta se mueve *y responde*. Entonces deja de ser un
viaje y es una **persecución**. Se trabaja con la **brecha** $s(t)$ —la distancia a la
meta— y no con la posición. Si $v$ es el esfuerzo propio (velocidad) y $u$ el de la meta,

$$\dot{s} = u - v.$$

Lo desconocido es la **curva de reacción** $u = u(v)$: cómo cambia el movimiento de la meta
según el esfuerzo propio. De ella derivan dos cantidades: la **tasa de cierre**

$$r(v) := v - u(v),$$

—cuánto se acorta la brecha por unidad de tiempo, ya que $\dot s = -r(v)$— y el
**acoplamiento**

$$\beta(v) := \frac{du}{dv}, \qquad \text{de donde} \qquad \frac{dr}{dv} = 1 - \beta(v).$$

La **alcanzabilidad** exige que exista un esfuerzo factible con $v > u(v)$: la curva de
reacción debe cruzar por debajo de la diagonal de $45^\circ$. Si nunca lo hace, ningún
esfuerzo alcanza. Pero la pregunta operativa no es sólo si se puede alcanzar, sino qué pasa
cuando uno **empuja más fuerte**, y eso lo decide el signo de $1-\beta$ (Figura 1):

| Régimen | Condición | Al acelerar | Lectura |
|---|---|---|---|
| Zenón | $\beta < 1$ | la brecha cierra más rápido | alcanzable (se *siente* asintótico, es finito) |
| Cinta | $\beta = 1$ | no cambia nada | filo de cuchillo |
| Reina Roja | $\beta > 1$ | cierra más lento o se abre | empujar es contraproducente |

Las tres tienen una imagen. **Zenón**: Aquiles y la tortuga —parece que siempre se escapa
por un pelo, pero se la alcanza porque los pasos se achican. **Cinta**: una escalera mecánica
que baja mientras uno sube al mismo paso —correr no cambia nada. **Reina Roja**: cuanto más
se corre, más corre el otro; hay que "correr para quedarse en el mismo lugar".

![**Figura 1. La tricotomía del acoplamiento.** Curva de reacción $u(v)$ de la meta frente a la diagonal $u=v$ (línea punteada). Donde la curva queda por debajo de la diagonal, $v>u$ y la brecha se cierra (región alcanzable). La pendiente de la curva es $\beta$: menor que 1 (Zenón, libre), igual a 1 (cinta, filo) o mayor que 1 (Reina Roja, cautivo). El signo de $1-\beta$ —no la posición de la curva— decide qué pasa al acelerar.](../artifacts/fig1_tricotomia.png){width=80%}

## 4. La libertad como acoplamiento

Las dos partes se juntan aquí. En el campo de §2 la persona empuja hacia su meta; el entorno
—segundo jugador— contra-adapta sus valencias, y ese arrastre de la meta en respuesta al
esfuerzo es exactamente la curva de reacción $u(v)$ de §3. El acoplamiento $\beta = du/dv$ es
la ganancia con que el entorno responde a lo que la persona hace. Sobre esa cantidad
definimos:

> **Definición (libertad).** La libertad de una persona respecto de una meta, en un campo
> dado, es el margen
> $$\mathcal{L}(v) \;:=\; \frac{dr}{dv} \;=\; 1 - \beta(v),$$
> el progreso neto (cierre de brecha) que compra cada unidad de esfuerzo. La persona es
> **libre** respecto de esa meta cuando $\beta < 1$; el grado de libertad es la magnitud de
> $1-\beta$.

La tricotomía se vuelve entonces una taxonomía de campos: **libres** ($\beta<1$), **de
cinta** ($\beta=1$, libertad nula) y **cautivos** ($\beta>1$, libertad negativa: el esfuerzo
se vuelve en contra). Cuatro consecuencias precisan la idea.

**La libertad no se siente; se mide.** A esfuerzo *constante* uno observa $\dot s = u(v)-v$,
es decir el *valor* de la reacción en un punto, pero nada de su *pendiente* $\beta$. Una
persecución a velocidad fija no puede distinguir Zenón de Reina Roja. En términos de la
definición: la libertad no es introspectable desde una conducta invariante. De ahí la
ilusión de Zenón —sentirse atrapado siendo libre— y su recíproca —creerse libre en un campo
cautivo—.

**El test operativo.** Para conocer $\beta$ hay que *variar* el esfuerzo: la entrada debe ser
persistentemente excitante. Con dos niveles de esfuerzo,

$$\hat{\beta} = 1 + \frac{\Delta \dot s}{\Delta v}.$$

Se acelera y se lee la respuesta de la brecha: si cierra más rápido ($\Delta\dot s<0$),
$\hat\beta<1$, campo libre; si no cambia, $\hat\beta\approx1$, filo; si cierra más lento o se
abre ($\Delta\dot s>0$), $\hat\beta>1$, campo cautivo —conviene dejar de empujar y cambiar el
juego. Con ruido, $\dot s_i = u(v_i)-v_i+\varepsilon_i$: se contrasta $H_0:\beta\ge1$ contra
$H_1:\beta<1$ con un test secuencial, perturbando hasta cruzar el umbral de confianza (Wald,
1945).

**Conocer la propia libertad cuesta.** Cada sondeo —desviar el esfuerzo de la persecución
codiciosa para medir la respuesta— gasta progreso ahora a cambio de información sobre el
régimen. Es un problema de control dual (Feldbaum, 1960–1961): la amplitud óptima del sondeo
equilibra lo que se aprende contra lo que se pierde. La libertad es medible, pero medirla
tiene precio.

**Lectura lewiniana.** En el vocabulario de §2, $\beta > 1$ es una **barrera dinámica**: no
está en el espacio vital —no hay región bloqueada— sino en el acoplamiento; el campo cancela
el esfuerzo sin ningún muro. Y las inercias del juego fijan el régimen. Cuando la norma es
más rígida que la persona ($\mu \gg \lambda$) el individuo se pliega al campo
—**socialización**, tendencia a $\beta$ alto—; cuando la persona es más rígida que la norma
($\lambda \gg \mu$) el campo se pliega al individuo —**liderazgo** o cambio social, $\beta$
bajo—. El ciclo lewiniano de *descongelar → mover → recongelar* es, en esta lectura, bajar
$\beta$ por debajo de $1$, moverse y volver a subirlo.

## 5. Alcance y conclusión

La medida es **local y relativa**: $\beta$ se define respecto de una meta y un campo, y
$\mathcal{L}=1-\beta$ es la derivada de la tasa de cierre en un punto de operación; nada
obliga a que $\beta$ sea constante a lo largo de la persecución. No es una medida global de
libertad ni lleva carga moral: un campo puede ser liberador para una meta y cautivo para
otra. Tampoco afirma que toda situación humana se reduzca a una brecha escalar; $s$ y $v$ son
la forma más simple donde la definición se ve con nitidez, y el campo vectorial de §2 es su
generalización natural.

Con esas salvedades, la conclusión es una sola frase. Libre no es quien no tiene barreras,
sino aquel cuyo esfuerzo no es cancelado por el campo —y como eso no se percibe desde
adentro, saberlo exige perturbarse y mirar la respuesta.

## Referencias

1. Lewin, K. (1936). *Principles of Topological Psychology*. Nueva York: McGraw-Hill. doi:10.1037/10019-000
2. Lewin, K. (1943). Defining the "field at a given time". *Psychological Review*, 50(3), 292–310. doi:10.1037/h0062738
3. Isaacs, R. (1965). *Differential Games*. Nueva York: Wiley.
4. Richardson, L. F. (1960). *Arms and Insecurity* (N. Rashevsky y E. Trucco, eds.). Pittsburgh: Boxwood Press.
5. Kaldor, N. (1934). A classificatory note on the determinateness of equilibrium. *The Review of Economic Studies*, 1(2), 122–136. doi:10.2307/2967618
6. Van Valen, L. (1973). A new evolutionary law. *Evolutionary Theory*, 1, 1–30.
7. Dawkins, R. y Krebs, J. R. (1979). Arms races between and within species. *Proceedings of the Royal Society B*, 205(1161), 489–511. doi:10.1098/rspb.1979.0081
8. Feldbaum, A. A. (1960–1961). Theory of dual control, I–IV. *Automation and Remote Control*, 21–22.
9. Wald, A. (1945). Sequential tests of statistical hypotheses. *Annals of Mathematical Statistics*, 16(2), 117–186. doi:10.1214/aoms/1177731118
10. Vaswani, A. et al. (2017). Attention is all you need. *Advances in Neural Information Processing Systems* 30. arXiv:1706.03762

*Fuentes primarias del proyecto: `sources/lewin-former-session.md` (formalización del campo)
y `sources/problema-persecucion-destino-movil.md` (persecución y acoplamiento). El problema
clásico de persecución a igual velocidad —"el león y el hombre", atribuido a Besicovitch— es
la frontera $\beta = 1$. Los umbrales de acoplamiento reaparecen en Richardson (carreras
armamentistas), Kaldor (teorema de la telaraña) y Van Valen y Dawkins–Krebs (Reina Roja).*
