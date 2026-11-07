---
id: 90e04893-b645-40ee-9ce5-2c7215902e52
title: "La carrera de las reglas"
series: "Libertad cuantificada y reglas de autómatas — volumen 3"
lang: es
---

## Resumen

Dos jugadores se afectan mutuamente, y cada uno corrige despacio su propia regla para equivocarse
menos. Este volumen pregunta adónde lleva esa carrera de correcciones. En el caso más chico que la
contiene, todo se calcula a mano, y la respuesta es una de tres: las reglas se asientan, giran para
siempre o se alejan sin cota. Cada jugador, mirado solo, está en su mejor regla; la carrera puede
igual no llegar nunca a ella. Tres resultados lo sostienen, demostrados y verificados paso a paso en el paper, y una sola resta entre dos pendientes decide cuál de los tres
destinos toca.

## De dónde viene

El volumen 2 trató, entre otros casos, dos personas que se responden: el esfuerzo de cada una, en cada paso, es
una pendiente por el esfuerzo de la otra más una constante, $v_{t+1}=u_t+1$ y
$u_{t+1}=\gamma v_t+1$. Allí las pendientes y las constantes estaban fijas, y la pregunta era si
una desviación se apaga. Este volumen deja que las constantes cambien.

Cada constante, y no la ecuación entera, es la **regla** de un jugador: un número que el jugador
suma a su respuesta al otro y puede corregir. La sección 2 repite lo que hace falta, así que este
volumen se puede leer solo.

## 1. La pregunta

Un perseguidor $P$ y un evasor $E$ se mueven en una recta. Cada uno tiene una regla: un número que
suma, en cada paso, a su respuesta a la posición del otro. Las posiciones cambian rápido; las reglas, despacio. Después de
cada ronda, cada jugador mira cuánto falló y corrige un poco su regla para fallar menos la próxima
vez. La pregunta es qué hacen las reglas a la larga.

**Lo que cambia para el lector:** las reglas pasan de ser datos fijos a ser lo que se mueve, con su
propio destino.

## 2. Dos escalas

La **parte rápida** es la del volumen 2. Las posiciones $x_P$ y $x_E$, los esfuerzos de allá, responden una a la otra con
pendientes fijas $\alpha$ y $\beta$, y cada jugador agrega su regla, $\theta_P$ o $\theta_E$:

$$x_P^{t+1}=\alpha\,x_E^{t}+\theta_P,\qquad x_E^{t+1}=\beta\,x_P^{t}+\theta_E .$$

Con $|\alpha\beta|<1$ las posiciones se asientan en un único **punto de asiento**, cualquiera sea el
arranque. Es donde las dos posiciones dejan de cambiar: poner $x^{t+1}=x^{t}$ en las dos
ecuaciones y resolverlas da, con $\Delta=1-\alpha\beta$,

$$x_P^\ast=\frac{\theta_P+\alpha\,\theta_E}{\Delta},\qquad x_E^\ast=\frac{\beta\,\theta_P+\theta_E}{\Delta}.$$

El volumen 2 es el caso $\alpha=1$, $\beta=\gamma$, con las dos reglas iguales a 1.

Cada jugador tiene un **objetivo**, el error que quiere achicar. El perseguidor quiere que su
próxima posición caiga donde está el evasor: su error es $\tfrac12(x_P^{+}-x_E)^2$, con $x_P^{+}$
su próxima posición. El evasor quiere que la suya caiga en el punto opuesto al perseguidor: su
error es $\tfrac12(x_E^{+}+x_P)^2$.

La **parte lenta** es la corrección de las reglas. Entre una corrección y la siguiente, las
posiciones tienen tiempo de asentarse. Cada jugador corre su regla en la dirección que más baja su
error, con las posiciones asentadas y la regla del otro tal como está.

**Lo que cambia para el lector:** hay un juego de dos escalas con todo explícito: dos pendientes,
dos reglas y dos errores.

## 3. Lo que cada jugador ve

Un par de reglas es **estacionario** cuando ninguno de los dos jugadores tiene corrección que hacer.
Es un **Nash miope** cuando además cada jugador, con las posiciones asentadas congeladas, no mejora
moviendo sólo su regla un poco. «Nash» nombra un punto donde nadie gana cambiando sólo lo suyo; «miope»,
que el jugador no anticipa que, si cambia su regla, las posiciones se reacomodan.

**Resultado 1 (estacionario no es lo mismo que Nash miope).** Todo Nash miope es estacionario. Lo
recíproco falla: hay estacionarios donde un jugador mejora moviendo su regla en una dirección y
empeora en otra, y un estacionario así no es Nash miope. Si el error de cada jugador, con segundas derivadas continuas, se curva hacia arriba en su propia
regla, el estacionario es un Nash miope estricto, uno donde mover sólo la propia regla un poco, en
cualquier dirección, empeora; con reglas de varias coordenadas, «se curva hacia
arriba» es que la matriz de segundas derivadas sea definida positiva, $z^\top Hz>0$ para todo
$z\neq0$.

**Lo que cambia para el lector:** que nadie quiera corregir no dice todavía que cada uno esté en su
mejor regla, y la curvatura de cada error lo decide.

## 4. El juego en forma cerrada

**Resultado 2 (el campo lento es lineal).** Con las posiciones asentadas, cuánto sube el error de
cada jugador al subir su propia regla es

$$\bar q_P=x_P^\ast-x_E^\ast,\qquad \bar q_E=x_E^\ast+x_P^\ast,$$

Cada una es una suma de las dos reglas con coeficientes fijos, así que las dos juntas son una matriz
por las reglas, $\bar q=J\,\theta$: cada fila dice cuánto cambia la pendiente del error de un jugador, en
su propia regla, con cada una de las dos reglas. La **traza** $\operatorname{tr}J$ es la suma de la diagonal, y el
**determinante**, $\det J=J_{11}J_{22}-J_{12}J_{21}$:

$$J=\frac1\Delta\begin{pmatrix}1-\beta&\alpha-1\\1+\beta&1+\alpha\end{pmatrix},\qquad
\operatorname{tr}J=\frac{2+\alpha-\beta}{\Delta},\qquad \det J=\frac2\Delta>0 .$$

Como $\det J\neq0$, el único
estacionario es $\theta=0$, donde los dos errores valen cero. La curvatura del error de cada jugador
en su propia regla vale 1, así que $\theta=0$ es un Nash miope estricto, para todas las pendientes
con $|\alpha\beta|<1$.

La corrección lenta se trata como un movimiento continuo, en un tiempo lento $s$, y el punto sobre
$\theta$, $\dot\theta$, es su velocidad de cambio. Las reglas se mueven en contra de $\bar q$,
$\dot\theta=-\bar q=-J\theta$: cada una baja por su propio error. $J$ es la suma
de la identidad, que es la curvatura de cada error, y de un término que viene de cómo las posiciones
se reacomodan cuando cambia una regla.

**Lo que cambia para el lector:** el juego entero de las reglas cabe en una matriz de dos por dos,
y cada jugador, mirado solo, está bien en $\theta=0$.

## 5. Tres destinos

Como $\det J>0$, el destino lo decide el signo de la traza, es decir el signo de $2+\alpha-\beta$.
Con traza positiva las reglas se acercan a $\theta=0$, en espiral o no; con traza negativa se
alejan; con traza cero dan vueltas en una órbita cerrada.
La cantidad $\beta-\alpha$ mide cuánto más reacciona el evasor al perseguidor que el perseguidor
al evasor.

**Resultado 3 (los tres destinos).** Para todo arranque distinto de $\theta=0$:
- si $\beta-\alpha<2$, las reglas convergen a $\theta=0$, y lo hacen exponencialmente;
- si $\beta-\alpha=2$, las reglas giran para siempre en una órbita cerrada alrededor de $\theta=0$,
  con frecuencia angular $\omega=\sqrt{2/\Delta}$, sin llegar;
- si $\beta-\alpha>2$, las reglas se alejan sin cota.

El ejemplo fija $\alpha=-\tfrac12$: la posición del perseguidor se mueve medio paso en contra de la
del evasor. El dial es $\beta$, y el borde está en $\beta=1{,}5$. La tabla da, desde $\theta=(1,0)$,
la distancia de las reglas a $\theta=0$ en el tiempo lento $s=20$, un horizonte
elegido para mostrar la tendencia.

| $\beta$ | $\operatorname{tr}J$ | destino | distancia en $s=20$ |
|---|---|---|---|
| 0,5 | 0,80 | convergen | menos de 0,001 |
| 1,2 | 0,19 | convergen | 0,17 |
| 1,5 | 0 | giran, período 5,88 | entre 0,96 y 1,39 siempre |
| 1,8 | −0,16 | se alejan | 7,1 |

En los cuatro casos $|\alpha\beta|<1$: la parte rápida se asienta siempre. La que se desarma es la
lenta. El juego del volumen 2 con $\gamma=\tfrac12$, es decir $\alpha=1$ y $\beta=\tfrac12$, tiene
$\beta-\alpha=-\tfrac12$ y $\operatorname{tr}J=5$: si sus constantes se volvieran reglas, convergerían.

**Lo que cambia para el lector:** dos jugadores cuyo único estacionario es la mejor regla de cada uno
pueden girar alrededor de él para siempre o escaparse, y una sola resta, $\beta-\alpha$, dice cuál.

## 6. Trabajo previo

La caracterización de los Nash locales en juegos continuos por condiciones de segundo orden es de
Ratliff, Burden y Sastry (2016, *IEEE Transactions on Automatic Control* 61(8), 2301–2307,
doi:10.1109/TAC.2016.2583518). Que el aprendizaje por gradientes en juegos pueda evitar un Nash
estricto, o converger a puntos que no lo son, es de Mazumdar, Ratliff y Sastry (2020, *SIAM Journal
on Mathematics of Data Science* 2(1), 103–131, doi:10.1137/18M1231298); el Resultado 3 es un caso
en forma cerrada.

Lo que este volumen agrega: un juego de reglas de dos escalas resuelto entero en forma cerrada, con
sus tres destinos decididos por una sola resta.

## 7. Alcance

Los Resultados 2 y 3 son del juego de este volumen: estados y reglas de una dimensión, errores
cuadráticos. Que la corrección real, con pasos chicos y constantes, siga la ecuación
$\dot\theta=-J\theta$ es un teorema aparte, con sus propias condiciones. Para un juego general vale
una versión local, donde decide el signo de la parte real de los autovalores de $J$, los números $\lambda$
con $Jz=\lambda z$ para algún $z\neq0$. A diferencia del factor por paso del volumen 2, acá el
tiempo es continuo y las reglas se asientan cuando esa parte real es positiva. Ese teorema general tiene partes
todavía sin demostrar.

## 8. En el paper

Cada resultado tiene su enunciado en el paper, con su demostración. La marca ⊢ dice que esa
demostración está verificada por completo, con un programa que revisa demostraciones paso a paso:

| Resultado | En el paper |
|---|---|
| 1, estacionario y Nash miope | [Proposición 6][187a887c] ⊢ |
| 1, segundo orden con reglas de varias coordenadas | [Proposición 6][187a887c] ⊢ |
| 2, la parte rápida y su punto | [Proposición 9][fd9648e7] ⊢ |
| 2, el campo lento es $J\theta$ | [Proposición 9][fd9648e7] ⊢ |
| 2, curvaturas iguales a 1 | [Proposición 9][fd9648e7] ⊢ |
| 2, $\det J=2/\Delta$ | [Proposición 9][fd9648e7] ⊢ |
| 3, convergen | [Proposición 9][fd9648e7] ⊢ |
| 3, giran | [Proposición 9][fd9648e7] ⊢ |
| 3, se alejan | [Proposición 9][fd9648e7] ⊢ |

Los números de los ejemplos salen de la matriz $J$ y de integrar $\dot\theta=-J\theta$.

## Lo que sigue

El volumen 4 se queda con este mismo juego y pregunta por el giro: qué parte de $J$ lo produce, por
qué no es la Reina Roja del volumen 1, cómo depende de la parte rápida, qué cambia si los jugadores
anticipan, y cómo se mide sin esperar a que empiece.

<!-- Referencias al paper: las genera analysis/doc_refs.py desde manuscript/result-ids.json; no editar a mano. -->
[187a887c]: paper.md#k6-estacionariedad-necesaria-para-nash-no-suficiente "ref:187a887c-180d-49e7-8fdb-640275124ece"
[fd9648e7]: paper.md#k9-el-caso-lineal-cuadrático-resuelto-por-completo "ref:fd9648e7-6f62-40a1-921b-3c7b501027ff"
