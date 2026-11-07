---
id: ef502799-8b23-444f-9566-57348bad9485
title: "La Reina Roja de las reglas"
series: "Libertad cuantificada y reglas de autómatas — volumen 4"
lang: es
---

## Resumen

Dos jugadores corrigen despacio sus reglas, y a veces las reglas giran para siempre alrededor de un
punto al que ninguno llega. Este volumen pregunta qué produce ese giro y cómo se lo detecta: un solo
objeto, la matriz que mueve las reglas, leída desde cinco lados. Seis
resultados, demostrados y verificados paso a paso en el paper, lo responden.

Girar exige que los efectos cruzados de las reglas tengan signos opuestos, que lo que acerca a uno
aleje al otro, y ningún cambio de
unidades lo quita. Este giro no es la Reina Roja de un perseguidor cuya meta responde a cada esfuerzo extra
alejándose más de lo que él avanza: ninguna de las dos condiciones implica la otra.

Las posiciones de los
jugadores se ajustan rápido, y la velocidad del giro depende de cuánto les falta para dejar de
asentarse. Un jugador que anticipa puede
convertir un punto al que la carrera llegaba en una silla, un punto del que las reglas se alejan
por alguna dirección. Y el giro no se ve con las reglas quietas:
hay que empujarlas.

## De dónde viene

El volumen 3 resolvió una carrera de reglas en forma cerrada y encontró tres destinos: las reglas
se asientan, giran para siempre o se alejan. Este volumen se queda con el mismo juego y estudia el
giro. La sección 2 repite el juego, así que este volumen se puede leer solo.

## 1. La pregunta

Cuando las reglas de dos jugadores giran sin asentarse, cada uno corrige y el otro responde, sin
fin. La pregunta es qué parte de los efectos cruzados entre ellos produce el giro, de qué depende su
velocidad, y cómo un observador lo detecta antes de que empiece.

**Lo que cambia para el lector:** el giro deja de ser un tercer destino entre otros y pasa a ser un
objeto con causa, velocidad y medida.

## 2. El juego

Un perseguidor $P$ y un evasor $E$ tienen posiciones $x_P$, $x_E$ y **reglas** $\theta_P$,
$\theta_E$: números que cada uno suma, en cada paso, a su respuesta a la posición del otro. Las posiciones responden una a la
otra con pendientes fijas $\alpha$ y $\beta$:

$$x_P^{t+1}=\alpha\,x_E^{t}+\theta_P,\qquad x_E^{t+1}=\beta\,x_P^{t}+\theta_E .$$

Con $|\alpha\beta|<1$ las posiciones se asientan en un único **punto de asiento**. El perseguidor
quiere caer donde está el evasor, con error $\tfrac12(x_P^{+}-x_E)^2$; el evasor, en el punto
opuesto al perseguidor, con error $\tfrac12(x_E^{+}+x_P)^2$. Cada jugador corrige despacio su regla
en la dirección que más baja su error, con las posiciones ya asentadas.

Con $\Delta=1-\alpha\beta$ y las posiciones asentadas, la pendiente del error de cada jugador en
su regla es una suma de las dos reglas con coeficientes fijos: una matriz $J$ por las reglas, donde
cada fila dice cuánto cambia esa pendiente, la de un jugador, con cada regla. La corrección se trata como un
movimiento continuo en un tiempo lento; el punto sobre $\theta$, $\dot\theta$, es su velocidad de
cambio, y las reglas se mueven en contra de la pendiente, $\dot\theta=-J\theta$, con

$$J=\frac1\Delta\begin{pmatrix}1-\beta&\alpha-1\\1+\beta&1+\alpha\end{pmatrix},\qquad
\det J=\frac2\Delta>0 ,$$

con $\det J=J_{11}J_{22}-J_{12}J_{21}$, el **determinante**.

Las reglas convergen a $\theta=0$ si $\beta-\alpha<2$, giran en una órbita cerrada con frecuencia
angular $\omega=\sqrt{2/\Delta}$ si $\beta-\alpha=2$, y se alejan si $\beta-\alpha>2$. El ejemplo,
como en el volumen 3, fija $\alpha=-\tfrac12$; el giro está en $\beta=1{,}5$.

**Lo que cambia para el lector:** todo el juego cabe en una matriz $J$ de dos por dos, y las
preguntas de este volumen son preguntas sobre $J$.

## 3. Girar exige una parte antisimétrica

Toda matriz cuadrada se parte en una parte **simétrica**, $S_J=\tfrac12(J+J^\top)$, y una parte
**antisimétrica**, $A=\tfrac12(J-J^\top)$. En la simétrica, el efecto de la regla de $P$ sobre la
corrección de $E$ es igual al de la regla de $E$ sobre la de $P$; en la antisimétrica son opuestos:
lo que a uno lo acerca, al otro lo aleja.

Un **autovalor** de $J$ es un número $\lambda$, quizás complejo, con $Jz=\lambda z$ para algún
$z\neq0$; su parte imaginaria es la que hace girar. En imágenes, la parte simétrica es la forma
de un **paisaje**, con pozos y lomas, y la antisimétrica es la semilla del **giro**, que ningún
paisaje produce. Sin ella no hay giro, pero no siempre lo produce: si los dos efectos cruzados
tienen el mismo signo, un cambio de unidades la borra, y las reglas no giran.

**Resultado 1 (el giro exige la parte antisimétrica).** En cualquier dimensión, todo autovalor de
$J$ tiene su parte real entre el menor y el mayor autovalor de $S_J$, y su parte imaginaria acotada
por el tamaño de $A$, el mayor factor por el que $A$ estira un vector. Por lo tanto, si $S_J$ es
definida positiva, $z^\top S_Jz>0$ para todo $z\neq0$, todo autovalor tiene parte real positiva, sea cual sea $A$, y en este juego eso es
converger; y sin $A$ no hay giro.

En el ejemplo con $\beta=0{,}5$, $S_J=0{,}4\,I$ y las reglas convergen en espiral. Con $\beta=1{,}5$,
$S_J$ tiene autovalores $\pm0{,}40$, el tamaño de $A$ es 1,14 y la frecuencia del giro, 1,07, queda
por debajo.

**Silla de la dinámica.** Un punto del que las reglas se alejan en alguna dirección aunque se
acerquen en otra.

**Reina Roja rotacional.** Un estacionario, un punto donde nadie tiene corrección que hacer, está en
este régimen cuando las reglas no convergen y la falla es por giro, no por una silla de la dinámica. En dos dimensiones
eso pasa exactamente cuando los autovalores de $J$ son complejos y la traza, la suma de la diagonal,
no es positiva: el ciclo y el escape en espiral.

El volumen 1 llamó Reina Roja a otra cosa: un perseguidor cuyo blanco, cuando él acelera, acelera
más, con pendiente mayor que 1. En este juego la pendiente con que el evasor responde al perseguidor
es $\beta$, así que esa condición es $\beta>1$.

**Resultado 2 (las dos Reina Roja son independientes).** Hay pendientes con $\beta>1$ y sin Reina
Roja rotacional ($\alpha=0$, $\beta=1{,}5$, donde las reglas convergen en espiral), y pendientes con
giro y $\beta\le1$ ($\alpha=-1{,}1$, $\beta=0{,}9$). Ninguna condición implica la otra.

El motivo es de tipo: la condición de giro pide que los dos efectos cruzados de $J$, $J_{12}$ y
$J_{21}$, tengan signos opuestos, un dato de orden; la otra compara tamaños, un dato métrico. En el
ejemplo, $J_{12}$ es proporcional a $\alpha-1=-1{,}5$ y $J_{21}$ a $1+\beta$, positivo. Existe un cambio de
unidades de un jugador que vuelve simétrica a $J$ si y sólo si $J_{12}J_{21}>0$ o los dos son cero:
con signos opuestos, ningún cambio de unidades quita la parte que gira.

**Lo que cambia para el lector:** girar no es un accidente de las unidades; pide efectos cruzados
en que lo que acerca a uno aleja al otro: $J_{12}J_{21}<0$.

## 4. Cerca del borde de la parte rápida

La parte rápida se asienta mientras $|\alpha\beta|<1$. Su **factor de contracción**, el radio espectral de la parte rápida, es
$\rho=\sqrt{|\alpha\beta|}$: una desviación vuelve a su jugador cada dos pasos multiplicada por
$\alpha\beta$, así que por paso, en promedio, la distancia al punto de asiento se multiplica por
$\sqrt{|\alpha\beta|}$. Su margen es $1-\rho$, y se pierde cuando $\rho$ llega a 1.

**Resultado 3 (las escalas se acoplan).** En el ciclo, $\omega^2\,\Delta=2$ exactamente. Como
$\Delta=1-\alpha\beta$, con $\alpha\beta>0$ eso da $\omega=\sqrt2\,(1-\rho^2)^{-1/2}$, que crece sin
cota cuando $\rho$ tiende a 1.

| $\alpha$ | $\beta=\alpha+2$ | $\rho$ | $\omega$ |
|---|---|---|---|
| 0 | 2 | 0 | 1,41 |
| 0,2 | 2,2 | 0,66 | 1,89 |
| 0,4 | 2,4 | 0,98 | 7,07 |

Con $\alpha\beta<0$ pasa lo contrario: $\omega=\sqrt2\,(1+\rho^2)^{-1/2}$, menor que $\sqrt2$. En el
ejemplo, $\rho^2=0{,}75$ y $\omega=1{,}07$.

**Lo que cambia para el lector:** cuando las dos pendientes tienen el mismo signo, las reglas giran
más rápido justo cuando la parte rápida está por perder su margen; con signos opuestos, más lento.
Las dos escalas no son independientes.

## 5. Mirar más lejos cambia el juego

El jugador del volumen 3 es **miope**: congela las posiciones al calcular su corrección. Un jugador
que anticipa que las posiciones se reacomodan corrige otra cosa: su error con las posiciones ya
asentadas, que es la mitad del cuadrado de su corrección miope. Por eso su corrección es la miope
multiplicada por cuánto esa misma corrección cambia con su propia regla, $J_{11}$ o $J_{22}$.

**Resultado 4 (el juego que anticipa puede ser una silla de la dinámica).** Para el juego que anticipa,
$\theta=0$ es el mínimo de los dos errores, y es un punto donde ninguno gana cambiando sólo su regla
(un Nash estricto) salvo en $\beta=1$ o $\alpha=-1$. Pero su dinámica tiene matriz
$J^{\mathrm{full}}=DJ$, con $D=\mathrm{diag}(J_{11},J_{22})$, la diagonal de $J$, y su determinante es negativo, una silla,
exactamente cuando $\alpha<-1$ o $\beta>1$, dentro del dominio $|\alpha\beta|<1$ donde la parte
rápida se asienta.

En el ejemplo, con $\beta=1{,}2$ el juego miope converge y el que anticipa es una silla: el
determinante de $J^{\mathrm{full}}$ vale $-0{,}049$. Y al revés, si el perseguidor mantiene
$\alpha\ge-1$ y el evasor mantiene $\beta\le1$, ninguno de los dos produce la silla por su cuenta,
sin saber nada de la pendiente del otro.

**Lo que cambia para el lector:** anticipar no siempre ayuda; puede convertir en silla un punto al
que la carrera miope sí llegaba.

## 6. El giro no se ve con las reglas quietas

Todo lo anterior depende de $J$, y en particular de cómo se reacomodan las posiciones cuando cambia
una regla. Eso no se ve mirando el juego en reposo.

**Resultado 5 (lo quieto no distingue).** La **sensibilidad** es cuánto se mueven las posiciones
asentadas cuando una regla se mueve un poco. En el juego de la sección 2 la sensibilidad sale de las
pendientes, $\tfrac1\Delta\begin{pmatrix}1&\alpha\\\beta&1\end{pmatrix}$; lo que el reposo no dice es
si un juego real tiene esa forma.

Tómese un juego general, donde las posiciones responden a las reglas de cualquier forma suave y lo
que cada jugador corrige depende de las posiciones. Si hay al menos dos reglas, como acá, el juego se
puede cambiar con las reglas quietas en $\theta_0$. La parte rápida, su punto de asiento y todo lo
observable en $\theta_0$ quedan iguales, y la sensibilidad pasa a ser cualquier matriz. Por lo tanto, la misma observación es compatible
con $A=0$ y con $A\neq0$: con y sin la parte que hace girar.

**Resultado 6 (empujar sí distingue).** Si cada jugador corre su regla un poco, un eje por vez, y
espera a que las posiciones se asienten, el cociente entre el cambio de las posiciones y el empuje
tiende a la sensibilidad cuando el empuje tiende a cero. Con ella, y con lo que cada jugador ya sabe de su propio error —cómo su corrección depende de
las posiciones, y su curvatura—, se reconstruyen $A$ y $S_J$, y con ellas el destino.

Es el mismo principio que el volumen 1 aplicó al esfuerzo de una persona: una pendiente no se ve en
un punto quieto, porque dos curvas distintas pueden pasar por ese punto; se mide moviéndose un poco
y mirando la respuesta. Acá la pendiente es la sensibilidad de las posiciones a las reglas.

**Lo que cambia para el lector:** el giro del juego de reglas se mide con un protocolo, empujar y
esperar, y no con observación en reposo.

## 7. Trabajo previo

La partición del jacobiano de un juego en una parte potencial y una hamiltoniana, que gira, es de
Balduzzi y otros (2018, *Proceedings of ICML*, PMLR 80, 354–363, arXiv:1802.05642). La cota de la parte real de los
autovalores es de Bendixson (1902, *Acta Mathematica* 25, 359–365, doi:10.1007/BF02419030). Que el
aprendizaje por gradientes en juegos pueda evitar un Nash estricto es de Mazumdar, Ratliff y Sastry
(2020, *SIAM Journal on Mathematics of Data Science* 2(1), 103–131, doi:10.1137/18M1231298). La
Reina Roja es la metáfora de Van Valen (1973, *Evolutionary Theory* 1, 1–30).

Lo que este volumen agrega: la relación exacta entre la frecuencia del giro y el margen de la parte
rápida, la silla del juego que anticipa donde el miope converge, y la prueba de que, con las reglas
quietas, la parte que hace girar no se identifica.

## 8. Alcance

Los Resultados 2, 3 y 4 son del juego de este volumen: estados y reglas de una dimensión, errores
cuadráticos. El Resultado 1 vale en toda dimensión, y los Resultados 5 y 6 valen para juegos generales,
bajo la condición de que la parte rápida se asiente de manera uniforme, acercando las posiciones a
su punto de asiento para toda regla cercana, y de que ese punto cambie suavemente con las reglas.

Lo que este volumen dice de $J$ es de juegos donde la regla es un número que se suma; no se
traslada solo a juegos donde la regla es otra cosa, como una matriz ajustada por gradiente.

## 9. En el paper

Cada resultado tiene su enunciado en el paper, con su demostración. La marca ⊢ dice que esa
demostración está verificada por completo, con un programa que revisa demostraciones paso a paso:

| Resultado | En el paper |
|---|---|
| 1, cotas de la parte real e imaginaria | [Proposición 7][8a3810b0] ⊢ |
| 1, Reina Roja rotacional en dos dimensiones | [Definición 9][78a3e7a6] ⊢ |
| 2, las dos Reina Roja | [Proposición 8][904a7afe] ⊢ |
| 2, las unidades no quitan el giro | [Proposición 7][8a3810b0] ⊢ |
| 3, $\omega^2\Delta=2$ | [Proposición 9][fd9648e7] ⊢, [Corolario 2][2b5855b6] ⊢ |
| 4, Nash del juego que anticipa | [Proposición 9][fd9648e7] ⊢ |
| 4, la silla | [Corolario 7][1fdfbb65] ⊢ |
| 5, lo quieto no distingue | [Observación 6][813c0cf1] ⊢ |
| 6, empujar distingue | [Proposición 10][ab937ad4] ⊢ |

Los números de los ejemplos salen de la matriz $J$.

## Lo que sigue

El volumen 5 deja a los dos jugadores y vuelve a una sola persona, ahora con una conducta
concreta: una atención, que reparte peso entre lo que la rodea según cuánto se parece a lo que
busca. Pregunta cuándo su estado, empujado una y otra vez por esa atención, llega a un punto de
asiento, para toda trayectoria y no sólo cerca. La respuesta es una cantidad que la atención misma
define y que, cuando un solo signo lo permite, no hace más que bajar.

<!-- Referencias al paper: las genera analysis/doc_refs.py desde manuscript/result-ids.json; no editar a mano. -->
[1fdfbb65]: paper.md#k9-el-caso-lineal-cuadrático-resuelto-por-completo "ref:1fdfbb65-9ca2-4814-9721-6ab2771000c3"
[2b5855b6]: paper.md#k9-el-caso-lineal-cuadrático-resuelto-por-completo "ref:2b5855b6-ad0b-4353-8827-975f214947e8"
[78a3e7a6]: paper.md#k8-cooperativo-y-adversarial-j--s_j--a-y-la-reina-roja-rotacional "ref:78a3e7a6-a40a-4aa2-9fe9-3eea127c6366"
[813c0cf1]: paper.md#k11-la-reina-roja-tampoco-se-siente-se-mide-por-protocolo "ref:813c0cf1-fba7-4044-809b-65eec9502e7d"
[8a3810b0]: paper.md#k8-cooperativo-y-adversarial-j--s_j--a-y-la-reina-roja-rotacional "ref:8a3810b0-a262-4418-a4f8-c3c6837f042e"
[904a7afe]: paper.md#k8-cooperativo-y-adversarial-j--s_j--a-y-la-reina-roja-rotacional "ref:904a7afe-0941-4139-a577-6d118b197170"
[ab937ad4]: paper.md#k11-la-reina-roja-tampoco-se-siente-se-mide-por-protocolo "ref:ab937ad4-2858-4607-bfee-fe57377d74ea"
[fd9648e7]: paper.md#k9-el-caso-lineal-cuadrático-resuelto-por-completo "ref:fd9648e7-6f62-40a1-921b-3c7b501027ff"
