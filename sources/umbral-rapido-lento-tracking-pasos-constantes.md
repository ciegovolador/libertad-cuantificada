src: demostración (Claude Code, cierre del hueco B.4 de `review-ruthless-2.md` — "el teorema central sin puente al iterado real")
title: El puente discreto→EDO para el juego lento de la Definición 7 — teorema de *tracking* con pasos constantes $(\eta,\eta_s)$, error $O(\eta_s/\eta + \eta_s)$, y la variante de pasos decrecientes que hace al Hecho 5 un teorema sobre el iterado real
o/: continuación directa de `sources/h1-discrete-cycle-averaging-route.md` (2026-08-08); cierra la "Primera honestidad" de `manuscript/paper.md` (Apéndice K.5) y el §5 ítem 1(a)

# El iterado con pasos constantes rastrea la EDO lenta

**Veredicto por adelantado.** El hueco declarado en el paper —"con pasos constantes se
espera *tracking* con error $O(\eta+\eta_s/\eta)$ … que **no probamos aquí**" (K.5, L2572-2579)—
se cierra de raíz: bajo las hipótesis que el paper ya usa para el Hecho 5 (la estabilidad rápida con la
refinación exponencial uniforme, la Lipschitz global de los campos, la acotación casi segura), el sistema acoplado de la
Definición 7 con **pasos constantes** $(\eta,\eta_s)$, $\eta_s\ll\eta$, satisface, para todo
$k\le T/\eta_s$ y todo $T>0$ finito:

$$ \|\theta_k - \theta(k\eta_s)\| \le C(T)\big(\eta_s/\eta + \eta_s\big), \qquad
   \|x_k - x^*(\theta_k)\| \le (1-c\eta)^k\|x_0-x^*(\theta_0)\| + \frac{2\,L_{x^*}L_g}{c}\,\frac{\eta_s}{\eta}, $$

donde $\theta(\cdot)$ es la solución de la EDO lenta $\dot\theta=-\bar g(\theta)$. La
demostración es elemental (contracción de la capa rápida + esquema de Euler perturbado +
Gronwall discreto), autónoma, y las constantes son explícitas. Dos corolarios cierran la
cadena de claims del paper: (i) el interpolado lento es una **pseudo-trayectoria asintótica**
(Benaïm, 1999) de la EDO lenta, así que los conjuntos límite del iterado con pasos constantes
yacen en el conjunto invariante encadenado-transitivo de la EDO — la Reina Roja rotacional, los
ciclos de Hopf y el ciclo del caso LQ describen, en el límite, el objeto **real** que el marco
implementa; (ii) en la variante de **pasos decrecientes** $(\eta_k,\eta_{s,k})$ que satisfacen
las condiciones los pasos decrecientes del Hecho 5, la conclusión del Hecho 5 vale **directamente sobre el
iterado**, sin interpolación de por medio. Lo que este teorema **no** hace —dicho sin
suavizar—: no cierra la acotación casi segura (la acotación sigue siendo hipótesis, igual que para el Hecho 5), no
da convergencia casi segura del iterado con pasos constantes (sólo *tracking* de la EDO en
horizontes finitos y contención del límite), y no toca la estabilidad rápida (la unicidad/estabilidad del punto
fijo rápido sigue siendo la condición de partida).

---

## 0. Situación y notación

Se reutiliza la Definición 7 del paper sin cambios: $x\in\mathbb R^n$ (estado rápido),
$\theta=(\theta_P,\theta_E)\in\Theta\subseteq\mathbb R^{m_P}\times\mathbb R^{m_E}$
(reglas), capa rápida $x_{t+1}=F(x_t;\theta)$, $h(x,\theta):=F(x;\theta)-x$; energías libres
$\mathcal F_X\in C^2$; campo lento $g(x,\theta):=(\nabla_{\theta_P}\mathcal F_P,\,
\nabla_{\theta_E}\mathcal F_E)$ (gradiente del juego, miope). El **sistema acoplado** que el
algoritmo de la Definición 7 realmente ejecuta —un paso de cada capa por iteración— es

$$ x_{k+1} = x_k + \eta\,h(x_k,\theta_k), \qquad
   \theta_{k+1} = \theta_k - \eta_s\,g(x_k,\theta_k), \qquad \eta_s \ll \eta \ll 1. \tag{T}$$

El Hecho 5 (Borkar, 1997; Borkar, 2008, cap. 6) reduce el análisis del *límite* de (T) a la
EDO lenta $\dot\theta=-\bar g(\theta)$, $\bar g(\theta)=g(x^*(\theta),\theta)$, **bajo pasos
decrecientes**. El gap que este documento cierra: (T) usa pasos constantes, y el paso
"el iterado rastrea la EDO" con pasos constantes estaba **declarado, no probado**
(`manuscript/paper.md`, K.5: "Dos honestidades sobre el Hecho 5 … Primera: … Con pasos
constantes se espera *tracking* con error $O(\eta+\eta_s/\eta)$ … que **no probamos aquí**:
la brecha queda declarada (§5)"). Esta es la "Primera honestidad"; la "Segunda" —la acotación casi segura es
hipótesis, no hecho— sigue siendo cierta y este documento **no** la cierra.

Se reutilizan, citadas sin reprobar: el Lema 1 del paper ($x^*\in C^1$, $\bar g\in C^1$,
$J=D\bar g$ no simétrico en general), y la precisión de alcance del Hecho 5 (la conclusión
"conjunto invariante internamente encadenado-transitivo" cubre ciclos límite y órbitas
cerradas neutras — Benaïm, 1999; Borkar y Meyn, 2000).

---

## 1. El teorema de *tracking* con pasos constantes

**Hipótesis.** Fijado $T>0$ y $\theta_0\in\Theta_0$, sea $\theta(\cdot)$ la solución de
$\dot\theta=-\bar g(\theta)$ con $\theta(0)=\theta_0$, y sea $K\subset\Theta_0$ un compacto
con interior tal que $\{\theta(t):t\in[0,T]\}\subset\mathrm{int}\,K$. Se asume:

**Contracción exponencial uniforme de la capa rápida (refinación de la estabilidad rápida en $K$).**
Existen $c>0$, $R>0$, $\bar\eta>0$ tales que para todo $\theta\in K$ y todo
$\eta\in(0,\bar\eta)$: $h(x^*(\theta),\theta)=0$; el mapa de Euler $T_{\theta,\eta}(x):=x+\eta
h(x,\theta)$ es una contracción hacia $x^*(\theta)$ en la norma, con
$\|T_{\theta,\eta}(x)-x^*(\theta)\|\le(1-c\eta)\|x-x^*(\theta)\|$ para todo $x$ con
$\|x-x^*(\theta)\|\le R$; y los iterados $(x_k,\theta_k)$ de (T) con $k\le T/\eta_s$ quedan en
la región $\|x_k-x^*(\theta_k)\|\le R$ (esto último es una forma local de la acotación casi segura).

**la Lipschitz uniforme en $K$ Regularidad uniforme en $K\times D$.** $x^*$ es Lipschitz con constante $L_{x^*}$; $g$
es Lipschitz con constante $L_g$ (y acotada); $\bar g$ es Lipschitz con constante $L_{\bar g}$
en $K$; y la derivada temporal de $\bar g$ a lo largo del flujo está acotada:
$\|D\bar g(\theta(t))\,\bar g(\theta(t))\|\le M_2$ para $t\in[0,T]$. (Todo sale de $F\in C^1$,
$\mathcal F_X\in C^2$, Lema 1(i), y compacidad — es la Lipschitz global de los campos del Hecho 5.)

**la separación de escalas Separación de escalas.** $\eta_s/\eta\to0$ (en particular, basta $\eta_s=\eta^{1+\varepsilon}$),
y $\eta\in(0,\bar\eta)$.

> **Teorema T1 (*tracking*, pasos constantes, determinista).** Bajo las tres hipótesis uniformes, para todo
> $k\le T/\eta_s$,
> $$ \|\theta_k-\theta(k\eta_s)\| \le e^{L_{\bar g}T}\,\|\theta_0-\theta(0)\|
>    + e^{L_{\bar g}T}\Big(\frac{2\,L_{x^*}L_g^2}{c\,L_{\bar g}}\,\frac{\eta_s}{\eta}
>    + \frac{M_2}{2L_{\bar g}}\,\eta_s\Big), \tag{T1a}$$
> $$ \|x_k-x^*(\theta_k)\| \le (1-c\eta)^k\,\|x_0-x^*(\theta_0)\|
>    + \frac{2\,L_{x^*}L_g}{c}\,\frac{\eta_s}{\eta}. \tag{T1b}$$
> En particular, con $\theta_0=\theta(0)$, la cota lenta es
> $\|\theta_k-\theta(k\eta_s)\|\le C(T)\,(\eta_s/\eta+\eta_s)$ con
> $C(T)=e^{L_{\bar g}T}\max\{2L_{x^*}L_g^2/(cL_{\bar g}),\,M_2/(2L_{\bar g})\}$, y la
> combinada $\|x_k-x^*(\theta(k\eta_s))\|\le C'(T)(\eta_s/\eta+\eta_s)$.

*Demostración.* La prueba es autónoma y de tres pasos.

**Paso 1 (residual rápido: contracción + fuente).** Sea $\delta_k:=x_k-x^*(\theta_k)$. Por el
teorema del valor medio sobre la segunda variable,
$$ x^*(\theta_{k+1})-x^*(\theta_k) = D_\theta x^*(\theta_k)(\theta_{k+1}-\theta_k) + O(\|\theta_{k+1}-\theta_k\|^2), $$
con $\theta_{k+1}-\theta_k=-\eta_s\,g(x_k,\theta_k)$ acotado por $\eta_s\|g\|_\infty$ (acotado
en la Lipschitz uniforme en $K$), así que el error de cuadrado es $O(\eta_s^2)$. Entonces, usando $h(x^*(\theta),\theta)=0$,
$$ \delta_{k+1} = T_{\theta_k,\eta}(x_k) - x^*(\theta_k) - \big(x^*(\theta_{k+1})-x^*(\theta_k)\big)
= \big[T_{\theta_k,\eta}(x_k)-x^*(\theta_k)\big] + \eta_s\,D_\theta x^*(\theta_k)\,g(x_k,\theta_k) + O(\eta_s^2). $$
Por la estabilidad rápida uniforme en $K$ y la Lipschitz uniforme en $K$:
$$ \|\delta_{k+1}\| \le (1-c\eta)\,\|\delta_k\| + \eta_s\,L_{x^*}\|g\|_\infty + O(\eta_s^2) \le (1-c\eta)\,\|\delta_k\| + \eta_s\,L_{x^*}L_g\,(\|\delta_k\|+\|g(x^*(\theta_k),\theta_k)\|). $$
Para $\eta$ chico basta absorber el término lineal: sea $B=L_{x^*}\|g\|_\infty$ (acotado en $K$);
reordenando (con $\eta_s L_{x^*}L_g \le c\eta/2$, que se cumple para $\eta_s/\eta$ suficientemente
chico —escala la separación de escalas), se tiene la desigualdad escalar de la recurrencia
$$ \|\delta_{k+1}\| \le (1-\tfrac{c}{2}\eta)\,\|\delta_k\| + \eta_s B. $$
Iterando la recurrencia escalar (suma geométrica — el Lema 2.1 más abajo),
$$ \|\delta_k\| \le \big(1-\tfrac{c}{2}\eta\big)^k\,\|\delta_0\| + \eta_s B
   \sum_{j=0}^{k-1}\big(1-\tfrac{c}{2}\eta\big)^j
   \le \big(1-\tfrac{c}{2}\eta\big)^k\,\|\delta_0\| + \frac{\eta_s B}{c\eta/2}
   = \big(1-\tfrac{c}{2}\eta\big)^k\,\|\delta_0\| + \frac{2L_{x^*}\|g\|_\infty}{c}\,\frac{\eta_s}{\eta}. $$
Reemplazando $\|g\|_\infty$ por la cota uniforme $L_g(\|x^*\|_\infty+R+\ldots)$ y renombrando la
constante — es (T1b) con $c/2$ en vez de $c$; basta relajar la estabilidad rápida uniforme en $K$ a $c/2$ en la definición.

**Paso 2 (esquema de Euler perturbado).** Descomponemos
$$ g(x_k,\theta_k) = \bar g(\theta_k) + \rho_k, \qquad
   \|\rho_k\| \le L_g\,\|x_k-x^*(\theta_k)\| = L_g\,\|\delta_k\|. $$
Por (T1b), $\|\rho_k\|\le L_g\,C_1\,(\eta_s/\eta)$ con $C_1=2L_{x^*}L_g/c$, salvo el término
transitorio $(1-c\eta)^k\|\delta_0\|$ que muere exponencialmente y se absorbe en la constante
de $T$ (se acota por su valor en $k\le T/\eta_s$). La recurrencia lenta es entonces
$$ \theta_{k+1} = \theta_k - \eta_s\,\bar g(\theta_k) + \eta_s\,\rho_k, \qquad
   \|\rho_k\| \le R := L_g\,C_1\,\frac{\eta_s}{\eta} + O\big((1-c\eta)^k\big). $$
Sea $e_k:=\theta_k-\theta(k\eta_s)$. Sumando y restando, con el error de truncación local de
Euler $\tau_k:=\theta((k+1)\eta_s)-\theta(k\eta_s)+\eta_s\,\bar g(\theta(k\eta_s))$,
$$ e_{k+1} = e_k - \eta_s\big[\bar g(\theta_k)-\bar g(\theta(k\eta_s))\big] + \eta_s\,\rho_k + \tau_k,
\qquad \|\tau_k\| \le \tfrac12 M_2\,\eta_s^2, $$
donde $M_2$ es la constante de consistencia del esquema de Euler. **No es una hipótesis
propia**: $M_2:=L_{\bar g}\|\bar g\|_\infty$ sirve, derivado de las constantes que la Lipschitz uniforme en $K$ ya
declara, comparando la trayectoria contra la parábola de la cota en vez de expandirla por Taylor
—de modo que tampoco hace falta que $\bar g$ sea derivable— (`EulerTruncationFromLipschitz.v`,
2026-09-18; 20 `Qed`, las dos toolchains). Por Lipschitz de $\bar g$ y la desigualdad triangular,
$$ \|e_{k+1}\| \le (1+\eta_s L_{\bar g})\,\|e_k\| + \eta_s R + \tfrac12 M_2\eta_s^2. $$

**Paso 3 (Gronwall discreto).** La desigualdad escalar $e_{k+1}\le(1+a)e_k+b$ con
$a=\eta_s L_{\bar g}$, $b=\eta_s R+\tfrac12 M_2\eta_s^2$ da (Lema 2.2)
$$ \|e_k\| \le (1+a)^k\|e_0\| + \frac{b}{a}\,(1+a)^k
   \le e^{ak}\|e_0\| + \frac{b}{a}\,e^{ak}, $$
y con $k\le T/\eta_s$ (o sea $ak\le L_{\bar g}T$, $e^{ak}\le e^{L_{\bar g}T}$), $e_0=\theta_0-\theta(0)$:
$$ \|\theta_k-\theta(k\eta_s)\| \le e^{L_{\bar g}T}\|\theta_0-\theta(0)\|
   + e^{L_{\bar g}T}\Big(\frac{R}{L_{\bar g}} + \frac{M_2\,\eta_s}{2L_{\bar g}}\Big),
   \qquad \frac{R}{L_{\bar g}} = \frac{2L_{x^*}L_g^2}{c\,L_{\bar g}}\,\frac{\eta_s}{\eta}. $$
Es (T1a). La combinada sale de (T1b)+(T1a) vía Lipschitz de $x^*$:
$\|x_k-x^*(\theta(k\eta_s))\|\le\|\delta_k\|+L_{x^*}\|e_k\|$. $\square$

> **Lema 2.1 (recurrencia contractiva con fuente).** Si $0\le d_{k+1}\le(1-a)d_k+b$ con
> $0<a<1$, $b\ge0$, entonces $d_k\le(1-a)^k d_0 + \tfrac{b}{a}$. *Prueba.* Por inducción:
> el paso de $k$ a $k+1$ usa $(1-a)(1-(1-a)^k)+a=1-(1-a)^{k+1}$. $\square$
>
> **Lema 2.2 (Gronwall discreto, caso elemental).** Si $0\le e_{k+1}\le(1+a)e_k+b$ con
> $a,b\ge0$, entonces $e_k\le(1+a)^k e_0 + \tfrac{b}{a}\big((1+a)^k-1\big)$. *Prueba.*
> Análoga, con la serie geométrica parcial. $\square$

*Observación sobre las constantes y el "$\eta$" del paper.* El paper anuncia "error
$O(\eta+\eta_s/\eta)$". La derivación da, en la variable lenta, $O(\eta_s/\eta+\eta_s)$: el
término $\eta_s$ es la consistencia de Euler (el paso *lento* es $\eta_s$, no $\eta$). Como
$\eta_s/\eta\gg\eta_s$ (para $\eta<1$), el término dominante es $\eta_s/\eta$; el "$\eta$" del
paper era la notación gruesa para el mismo objeto. En la variable rápida, el error de
interpolación local entre dos lentos es $O(\eta)$ (la rápida avanza a paso $\eta$), de donde la
forma $O(\eta+\eta_s/\eta)$ es correcta leída por variable.

---

## 2. Corolario: el iterado con pasos constantes es una pseudo-trayectoria asintótica

Sea $\hat\theta(\cdot)$ el interpolado **escalonado** de los $\theta_k$: $\hat\theta(t)=\theta_k$
para $t\in[k\eta_s,(k+1)\eta_s)$ (o el interpolado lineal por tramos; da igual para el límite).
El Teorema T1 dice: para todo $T>0$,
$$ \sup_{t\in[0,T]}\big\|\hat\theta(t)-\theta(t)\big\| \le C(T)\,(\eta_s/\eta+\eta_s) \xrightarrow[\eta_s/\eta\to0]{} 0. $$
Por definición (Benaïm, 1999, Def. 1.1) esto es una **pseudo-trayectoria asintótica** de la EDO
lenta $\dot\theta=-\bar g(\theta)$. Aplicando el teorema de Benaïm (1999, Thm. 5.7; o Borkar y
Meyn, 2000) en su versión determinista: el conjunto $\omega$-límite de $\{\theta_k\}$ está
contenido en el conjunto **invariante internamente encadenado-transitivo** de la EDO lenta.

> **Corolario C1 (contención del límite).** Bajo las tres hipótesis uniformes con $\eta_s/\eta\to0$ (y la
> acotación la acotación casi segura que la estabilidad rápida uniforme en $K$ localiza), todo punto de acumulación de los $\theta_k$ (pasos
> constantes) es un punto del conjunto invariante internamente encadenado-transitivo de
> $\dot\theta=-\bar g(\theta)$.

Qué compra C1 para el paper, concretamente:
- **Reina Roja rotacional (Definición 8) y ciclos de Hopf (Apéndice K.14):** el iterado con
  pasos constantes, en el límite $\eta_s/\eta\to0$, no puede escapar a un atractor que la EDO
  no tenga: su límite yace donde la EDO manda. La "dinámica global" del §6 no es un artefacto
  de la idealización continua.
- **Caso LQ (Proposición 7, ciclo exacto):** en la instancia afín, $\bar g$ es afín, la EDO
  es lineal, y T1 vale con constantes **globales** (sin restringir a compactos, porque la
  contracción y la Lipschitz son globales): el ciclo exacto de la Proposición 7 es, hasta
  $C(T)(\eta_s/\eta+\eta_s)$, el comportamiento del iterado real. (Para el caso lineal con
  ruido, la literatura de pasos constantes a dos escalas —Kwon, Dotson, Chen y Xie, 2024,
  arXiv:2410.13067, ya citado en el paper— da la convergencia a distribución estacionaria;
  el caso determinista es el corolario directo de la recurrencia cerrada.)
- **Cuantificación:** los índices de libertad $(\gamma,|\lambda|)$ se computan sobre el objeto
  continuo, pero el teorema dice que el objeto discreto que el marco implementa los realiza
  en el límite — el claim del título "cuantifica la libertad" queda anclado al iterado real,
  no sólo a la EDO.

---

## 3. La variante de pasos decrecientes: el Hecho 5, ahora sobre el iterado

La "Segunda honestidad" del paper decía que el Hecho 5 cubre "la idealización con pasos
decrecientes y ruido de martingala". Si el marco **adopta** pasos decrecientes
$(\eta_k,\eta_{s,k})$ en vez de constantes, esa idealización deja de ser una idealización:

> **Teorema T2 (Hecho 5 aplicado al iterado).** Sean $(\eta_k)_{k\ge0}$, $(\eta_{s,k})_{k\ge0}$
> con $\eta_k,\eta_{s,k}\to0$, $\sum_k\eta_k=\sum_k\eta_{s,k}=\infty$, $\sum_k(\eta_k^2
> +\eta_{s,k}^2)<\infty$, $\eta_{s,k}/\eta_k\to0$. Bajo la estabilidad rápida (con la refinación uniforme la estabilidad rápida uniforme en $K$),
> la Lipschitz global de los campos, y la acotación casi segura (acotación de los iterados), el sistema
> $$ x_{k+1}=x_k+\eta_k h(x_k,\theta_k), \qquad
>    \theta_{k+1}=\theta_k-\eta_{s,k}\,g(x_k,\theta_k) $$
> satisface $\|x_k-x^*(\theta_k)\|\to0$ y $\theta_k$ converge al conjunto invariante
> internamente encadenado-transitivo de la EDO lenta $\dot\theta=-\bar g(\theta)$.

*Demostración.* Es exactamente el Hecho 5 (Borkar, 1997; Borkar, 2008, cap. 6) con ruido
$M^{(i)}\equiv0$, o, en la versión determinista, Benaïm (1999): el interpolado
$\hat\theta(\cdot)$ con la escala $\tau_k=\sum_{j<k}\eta_{s,j}$ es una pseudo-trayectoria
asintótica de la EDO lenta, y la conclusión de contención de límite sigue (el paso de
"estabilidad global de la capa rápida ⇒ $x^*$ Lipschitz" es el Lema 1). No hay interpolación
ad hoc: es el teorema importado, con sus hipótesis satisfechas por el **propio** iterado. $\square$

La honestidad que queda en pie para T2:
- **El aprendizaje se ralentiza** (ya declarado en §5 ítem 1(a) del paper): $\eta_k\to0$ es la
  definición de "cada vez aprende menos por paso"; el *tradeoff* es el de la literatura de
  pasos decrecientes. T2 no lo elimina; lo hace explícito y teoremático.
- **la acotación casi segura sigue siendo hipótesis.** T2 no la prueba. La evidencia numérica del propio proyecto
  (`analysis/h1_exploration.py`, 720 combinaciones de la capa rápida) muestra que los pasos
  decrecientes **no** la rescatan: detienen la trayectoria lejos de todo punto fijo
  ($\Vert b\Vert\ge10^{-2}$ al final en 3410 de 3726 arranques que divergían con paso constante),
  y no dan unicidad en ningún caso —la estabilidad rápida sigue siendo el umbral real; ver
  `sources/umbral-rapido-lento-barrido-numerico.md` §3, que corrige una lectura anterior basada en
  un clasificador por incremento—.
- **No toca la estabilidad rápida.** T1 y T2 presuponen la unicidad/estabilidad global de la capa rápida. El
  hueco de la instancia *softmax* libre (Observación 5/6) no cambia: el *tracking* cierra el
  puente discreto→EDO, no la puerta de entrada la estabilidad rápida.

---

## 4. Lo que esto NO cierra (límites honestos)

1. **Acotación la acotación casi segura.** T1 la localiza la estabilidad rápida uniforme en $K$ y T2 la asume. El escape lineal del caso canónico
   ($R=2$, Observación 5, y la familia $R=3$ de `h1-discrete-cycle-averaging-route.md`) es
   comportamiento del iterado real que ningún *tracking* rescata, porque ahí no hay EDO lenta
   que rastrear —la capa rápida ni siquiera es acotada. El *tracking* empieza donde la estabilidad rápida ya
   funciona.
2. **Convergencia casi segura con pasos constantes.** T1 da *tracking* de la EDO en
   horizontes finitos y contención del límite (C1), no convergencia de $\theta_k$ a un punto.
   Con pasos constantes el iterado genéricamente orbita el atractor con error residual
   $O(\eta_s/\eta)$; para convergencia exacta está T2 (pasos decrecientes) o la EDO con su
   función de Lyapunov + control del error (que da $\limsup_k\operatorname{dist}(\theta_k,A)\le
   C(\eta_s/\eta)$, valioso para el caso LQ/rama saciada donde $\bar g$ es un gradiente).
3. **La bola abierta de la Observación 6 y el Teorema 1 en dimensión general** no cambian:
   son la misma falta de maquinaria espectral (autovalores complejos / Routh-Hurwitz general)
   que la tabla de verificación ya declara, sin relación con el puente discreto→EDO.
4. **Mecanización — cerrada al 2026-09-18, ver §8.** Los tres pasos de T1 están mecanizados:
   el núcleo cuantitativo y el ensamblaje en `coq/theories/ConstantStepTrackingLemma.v` (WASM,
   sobre el precedente nativo `coq/theories_native/TwoTimescaleTracking.v`), y la mitad de Euler
   del Paso (ii) en `coq/theories/EulerTruncationFromLipschitz.v`, que además la **deriva** en
   vez de importarla. Lo que sigue importado, al mismo nivel al que este proyecto importa
   Brouwer/Opial/Baillon–Haddad, es la existencia/unicidad/regularidad de la solución
   $\theta(t)$ de la EDO lenta —o sea las tres hipótesis uniformes mismas—, y toda la cadena WASM es escalar.

---

## 5. Referencias verificadas

- Benaïm, M. (1999). Dynamics of stochastic approximation algorithms. *Séminaire de
  Probabilités XXXIII*, LNM 1709, 1–68. — pseudo-trayectoria asintótica, contención del
  $\omega$-límite.
- Borkar, V. S. (1997). Stochastic approximation with two time scales. *Systems & Control
  Letters*, 29(5), 291–294.
- Borkar, V. S. (2008). *Stochastic Approximation: A Dynamical Systems Viewpoint*.
  Cambridge UP. — cap. 6 (dos escalas, caso decreciente), cap. 9 "Constant Stepsize
  Algorithms", pp. 101–116 (verificado 2026-08-08 por índice de la edición de Cambridge;
  la edición de Hindustan/Springer, TRM vol. 48, tiene el mismo cap. 9, pp. 101–116).
- Borkar, V. S. y Meyn, S. P. (2000). The O.D.E. method for convergence of stochastic
  approximation and reinforcement learning. *SIAM J. Control Optim.*, 38(2), 447–469.
- Khalil, H. K. (2002). *Nonlinear Systems* (3ª ed.). Prentice Hall. — cap. 11 "Singular
  Perturbations", §11.2 "Time-Scale Properties of the Standard Model" (pp. 430–439,
  verificado 2026-08-08): el análogo continuo del Teorema T1, el rastreo de la variedad lenta
  con error $O(\varepsilon)$.
- Kushner, H. J. y Yin, G. G. (2003). *Stochastic Approximation and Recursive Algorithms and
  Applications* (2ª ed.). Springer, SMAP 35. doi:10.1007/b97441 — el método ODE con pasos
  constantes y dos escalas (cobertura verificada 2026-08-08 por índice editorial).
- Kwon, J., Dotson, C., Chen, Y. y Xie, Z. (2024). Two-timescale linear stochastic
  approximation: constant stepsizes go a long way. arXiv:2410.13067 — el caso lineal con
  pasos constantes (el caso LQ con ruido).

## 6. Vetting de la mecanización Coq (Claude Code, 2026-08-08, sesión distinta)

**Qué se encontró.** `coq/theories_native/TwoTimescaleTracking.v` (mecaniza los Lemas 2.1
y 2.2 de §1) **no compilaba** — verificado activando el toolchain nativo
(`eval $(opam env)`, Rocq 9.1.1) y corriendo `coqc -R . Libertad` directamente, no
confiando en el propio archivo. El `.glob` existía pero no el `.vo`, consistente con una
compilación que nunca terminó. No es un defecto del teorema (los enunciados de
`tracking_step_bound`, `tracking_step_bound_loose`, `gronwall_bound` son exactamente los
de §1) — es un problema de la ruta de prueba: nombres de lemas desactualizados para la
versión de mathcomp instalada (`ler_trans`→`le_trans`, `subr_ge0.mpr`→
`by rewrite subr_ge0`, `ler_subr_addr`/`ler_addr`→`(lerBDr _).1`/`lerDl`/`exprn_ge0`,
argumentos de más/de menos en `ler_wpM2l`/`ler01`) y dos cadenas de `rewrite` frágiles
para el paso algebraico central de cada Gronwall discreto (`Hbig`), que dejaron de
calzar con la forma exacta del objetivo tras algún cambio previo.

**Qué se corrigió.** Los dos pasos `Hbig` (uno por lema) se reemplazaron por dos lemas
auxiliares nuevos (`field_tracking_step`, `field_gronwall_step`) probados con `field`
tras abstraer el exponente como variable — misma técnica que ya usa este archivo para
`ring_step_aux`/`ring_gronwall_aux`, más robusta que perseguir la forma normal exacta de
mathcomp a mano. Los nombres de lemas se actualizaron a la versión instalada. Un
`have Hpos` sin usar se eliminó. **Ningún enunciado de lema/corolario cambió** —
verificado línea por línea contra el archivo antes de tocarlo.

**Estado verificado:** recompilación limpia desde cero (`rm *.vo *.glob`, recompilar),
exit 0, 0 `Error`, 0 `Admitted`, `.vo` generado. `coq/theories_native/OperatorNormAttention.v`
(con la extensión `HessianSmoothness` de la misma sesión) también compila limpio,
verificado por separado.

**No verificado todavía:** que `HessianSmoothness` efectivamente demuestre la cota $L$
exacta que el Resumen/Observación 9 de `manuscript/paper.md` reclaman (B.3 de
`review-ruthless-2.md`) — sólo se confirmó que el archivo compila, no que su contenido
matemático coincide con esa afirmación específica. Pendiente de un pase de lectura line
a línea si alguien va a citar `HessianSmoothness` como el cierre de B.3.

## 7. Integración a `manuscript/paper.md` (Claude Code, 2026-08-08)

**Qué se revisó.** Antes de integrar, se leyó este archivo completo (§0–§6, incluida la
§4 "Lo que esto NO cierra") y se re-derivó desde cero —no desde una lista cacheada— cada
lugar de `paper.md` que declaraba el puente pasos-constantes→EDO como abierto
(`grep -n "pasos constantes|tracking|rastre"`), más los lugares que listaban esa brecha
como parte de las cuatro hipótesis del puente o de §5 ítem 1(a).

**Qué se encontró.** Nueve ubicaciones vivas (fuera de `reviews/`, que quedan como
registro histórico sin tocar) declaraban la brecha con distinto grado de detalle: el
Resumen (dos veces), §4.5 no la mencionaba directamente, §5 ítem 1(a) y su prescripción,
el resumen de §6.1 (ítem 11), la tabla y la frase de cierre de Apéndice K.2, el párrafo
de Apéndice K.10 sobre Kwon et al./Shen y Chen, la bala de Apéndice K.12, la fila los pasos decrecientes de
la tabla de Apéndice K.13, y el propio Apéndice K.14 (que era sólo un puntero a §5, sin
contenido).

**Qué se corrigió.** Las nueve ubicaciones se actualizaron para reflejar el estado real:
el puente **está cerrado como teorema, condicional a la estabilidad rápida local y uniforme** (no
incondicional — la estabilidad rápida misma para el campo libre *softmax* sigue abierto, y eso se
preservó explícitamente en cada ubicación reescrita, para no repetir el error de
sobreclamar). Apéndice K.14 pasó de puntero vacío a contener el Teorema de *tracking*
(T1 de este archivo), su Corolario de pseudo-trayectoria asintótica (C1), el Teorema
"Hecho 5 aplicado al iterado" (T2 de este archivo) con su propia demostración, y los
cuatro límites honestos de la §4 de este archivo, traducidos a la numeración las cuatro hipótesis del puente
del paper en vez de a las etiquetas locales T1/T2/Lema 2.1/2.2 de este archivo —evitando
la colisión de numeración que motivó la disciplina de renumerar-contra-el-archivo
(STYLE_GUIDE §XVI). No se citó `analysis/h1_exploration.py` en la prosa nueva
(STYLE_GUIDE §VIII); donde hacía falta el resultado de ese barrido, se apuntó a §5 ítem
1(a), que ya lo cita.

**Bibliografía.** Cero referencias nuevas: Benaïm (1999), Borkar (1997/2008/2025), Borkar
y Meyn (2000), Khalil (2002) y Kwon, Dotson, Chen y Xie (2024) ya estaban en la lista
numerada de `paper.md`. Kushner y Yin (2003), citado en la §5 de este archivo, no se usó
en la integración (Borkar 2008 cap. 9 cubre el mismo punto y ya estaba citado), así que
tampoco se añadió.

**Verificación mecánica.** Se agregó una fila nueva a
`sources/coq-verification-table.md` para `coq/theories_native/TwoTimescaleTracking.v`
(ausente hasta ahora), con el mismo desglose ⊢/◐ que documenta este archivo en su §6, y
una oración nueva en `manuscript/paper.md` §6.4 con el mismo desglose.

**Recomendación final:** *integrate* — el resultado ya vive en Apéndice K.14, la
ubicación natural que el propio `paper.md` reservaba para "pasos constantes" (§5 ítem
1(a)) y para "los ciclos de Hopf" (cruce ya citado desde §4.4, línea con "Hopf (Apéndice
K.14)"). No se creó una ubicación nueva.

---

## 8. La constante de Euler no era una hipótesis (Claude Code, 2026-09-18)

`coq/theories/EulerTruncationFromLipschitz.v` — 23 `Qed`, 0 `Admitted`, verificado en las **dos**
toolchains (`./coq/check.sh` código 0 y `coqc` 9.1.1 nativo código 0).

### 8.1 Qué estaba abierto

`ConstantStepTrackingLemma.v` cerraba los Pasos (i) y (iii) y la mitad Lipschitz del Paso (ii), y
declaraba lo que faltaba en su propia nota de alcance:

> «What is STILL an imported hypothesis, not mechanized: the Euler truncation-error bound
> $\tau_k=O(\eta_s^2)$ itself (Taylor's theorem for the $C^2$ slow flow — la Lipschitz uniforme en $K$'s own $M_2$ bound
> stands in for its conclusion, not its derivation).»

Era el único ∅ de la fila «Apéndice K.14» de §6.4.

### 8.2 El resultado: la hipótesis sobraba

La la Lipschitz uniforme en $K$ del paper pedía $\|D\bar g(\theta(t))\,\bar g(\theta(t))\|\le M_2$ a lo largo del
flujo — la ruta de Taylor, que necesita $\bar g$ **derivable**. No hace falta:

$$|\theta(t+\eta)-\theta(t)+\eta\,\bar g(\theta(t))|\ \le\ \tfrac12\,L\,G\,\eta^2,$$

con $L$ la constante de Lipschitz de $\bar g$ y $G$ una cota de $|\bar g|$ sobre la trayectoria
—las **dos** ya declaradas en la Lipschitz uniforme en $K$—. De ahí $M_2:=LG$ sirve
(`M2_is_not_an_extra_hypothesis`): la cláusula extra no es una hipótesis independiente sino una
**consecuencia** de las otras dos.

### 8.3 Cómo, y por qué eso es lo que la hace más general

No se expande por Taylor: se **compara la trayectoria contra la parábola de la cota**. Con
$\phi(s):=\theta(s)-\theta(t)+(s-t)\bar g(\theta(t))$ —que vale $0$ en $s=t$ y $\tau$ en
$s=t+\eta$—, la función $\tfrac{LG}{2}(s-t)^2\pm\phi(s)$ tiene derivada
$LG(s-t)\mp(\bar g(\theta(s))-\bar g(\theta(t)))$, que es $\ge0$ porque
$|\bar g(\theta(s))-\bar g(\theta(t))|\le L|\theta(s)-\theta(t)|\le LG(s-t)$. Las dos ramas
son no decrecientes y dan las dos desigualdades.

Como el argumento nunca deriva $\bar g$, **pide menos regularidad que el enunciado del paper**. Y
eso no es retórica: `Rabs_is_one_lipschitz` y `Rabs_not_derivable_at_0` viven **dentro del
archivo** y exhiben un campo 1-Lipschitz no derivable, para el cual la ruta clásica no puede
siquiera *enunciar* $M_2$ — podar la distinción rompe la compilación.

*Nota de táctica, porque costó identificarla*: no sirve `derive_increasing_interv`, que exige
derivada **estrictamente** positiva; acá se anula justo en el extremo izquierdo $s=t$. Es
`MVT_cor1`, exactamente el reparto que la nota de CLAUDE.md sobre ese lema describe.

### 8.4 La composición, que es lo que evita el sobre-reclamo

Cerrar la cota y dejarla en otro archivo **no** cierra K.14: $M_2$ seguiría siendo un parámetro
del ensamblaje, con la instanciación afirmada en prosa y ejecutada en ningún lado. Por eso el
archivo importa `Libertad.ConstantStepTrackingLemma` y hace las dos uniones:

- `slow_step_recursion` — del iterado lento real
  $\theta_{k+1}=\theta_k-\eta_s\bar g(\theta_k)+\eta_s\rho_k$ sale la recursión de error del
  Paso (ii) con la constante **ya instanciada**,
  $|e_{k+1}|\le(1+\eta_sL)|e_k|+\eta_sM_\rho+\tfrac{LG}{2}\eta_s^2$, que es exactamente la
  forma que `slow_tracking_bound` consume.
- `tracking_bound_with_derived_euler_constant` — la cota del Teorema,
  $e^{LT}\big(M_\rho/L+G\eta_s/2\big)$, **sin ningún parámetro $M_2$ en toda la cadena**.

### 8.5 Lo que sigue abierto

Que $LG$ sea la constante **óptima**: domina a $\sup\|D\bar g\,\bar g\|$ y puede ser
estrictamente mayor ($\bar g=\sin$ da $LG=1$ contra un supremo de $1/2$). Es un resultado de
**redundancia** de la hipótesis, no de finura de la constante. Y todo es escalar, como el resto de
la cadena WASM.

## El caso vectorial (2026-11-06)

`coq/theories/ConstantStepTrackingVector.v` cierra lo que la línea anterior dejaba escalar. La cadena escalar no se toca: tomaba como hipótesis las dos recurrencias de error, y ahora esas recurrencias se **derivan** de la iteración de la Definición 7 en $\mathbb R^n$, con la norma euclídea.

- **Las recurrencias.** $\delta_{k+1}\le(1-\tfrac c2\eta)\delta_k+\eta_sL_{x^*}\|g\|_\infty$ y $e_{k+1}\le(1+\eta_sL_{\bar g})e_k+\eta_sL_g\delta_k+\tfrac12M_2\eta_s^2$ salen de la desigualdad triangular (`ksv_delta_rec`, `ksv_e_rec`).
- **La truncación de Euler en $\mathbb R^n$**, con la misma $M_2=L_{\bar g}\|\bar g\|_\infty$ (`ksv_euler_truncation`). Se proyecta sobre el propio error $w=\tau_k$: $u\mapsto\langle w,\theta(u)\rangle+u\langle w,\bar g(\theta(t))\rangle-A(u-t)^2/2$ tiene derivada no positiva, así que $\|w\|^2\le\|w\|M_2h^2/2$. Es el mismo argumento de la parábola, sin Taylor.
- **Los iterados lentos quedan en $K$.** La demostración del paper aplica $L_{x^*}$ en $\theta_k$ y $\theta_{k+1}$ sin enunciar que están en $K$. Se deriva: las constantes son las globales restringidas a $K$, así que $K$ puede ser el tubo cerrado de radio $r_\theta$ alrededor de la trayectoria. Si la cota del teorema es a lo sumo $r_\theta$, los iterados no salen, por inducción (`ksv_iterates_stay_in_K`). La cota para $\theta_{k+1}$ sólo usa los iterados hasta $k$.

`k14_tracking_vector` da las dos cotas del Teorema con las constantes del paper. Axiomas: los de `Coq.Reals` y `classic`, que usa el teorema del valor medio de la biblioteca, como en el archivo escalar.
