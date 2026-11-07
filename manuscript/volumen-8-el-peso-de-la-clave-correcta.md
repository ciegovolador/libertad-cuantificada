---
id: 94a8b2bf-80f7-40c4-8608-5332b817a790
title: "El peso de la clave correcta"
series: "Libertad cuantificada y reglas de autómatas — volumen 8"
lang: es
---

## Resumen

Una atención que calcula la regla de un autómata reparte peso entre todos los vecindarios posibles,
y casi todo va al correcto. Este volumen mira el resto: el peso que la clave correcta pierde cuando
sube la temperatura. Si en lugar de redondear cada celda sortea su valor con esos pesos, se
equivoca a lo sumo con ese peso perdido. Tres resultados, demostrados y verificados paso a paso en el paper, dicen cuánto es en un paso, cuánto se acumula en un recorrido entero y
cuándo la clave correcta conserva la mitad del peso.

Una red entrenada para jugar a la Vida pone la misma pregunta frente a una medición. Una cota
calculada celda por celda dice hasta qué temperatura la clave correcta conserva la mitad del peso,
y la medición muestra dónde la pierde de verdad: más arriba, en la misma ventana en que la red deja
de acertar.

## De dónde viene

El volumen 7 calculó cuánto calor aguanta la regla de un autómata leída por atención cuando la
lectura se redondea a su signo: por debajo de una temperatura que depende de la separación entre
claves, el redondeo devuelve la regla exacta en todos los pasos. Este volumen deja el redondeo y
mira los pesos mismos, como probabilidades. La sección 2 repite lo que hace falta, así que este
volumen se puede leer solo.

## 1. La pregunta

Un **autómata celular** es un tablero de celdas, cada una viva o muerta, que cambia por una regla
fija: el nuevo valor de cada celda depende sólo de su **vecindario**, ella y sus vecinas. La
atención puede calcular esa regla, y con temperatura la calcula borrosa: reparte peso entre el
vecindario correcto y los demás. La pregunta es cuánto peso pierde el correcto, qué cuesta eso
cuando una celda elige su valor al azar con esos pesos, y qué pasa en una red real.

**Lo que cambia para el lector:** el error de la atención con temperatura tiene una medida
directa, el peso que no va a la clave correcta.

## 2. Lo que hace falta

La atención compara una **consulta** con cada **clave**, da más peso a las claves que más se
parecen y devuelve el promedio de los **valores** con esos pesos:

$$w_i=\frac{e^{\langle N,C_i\rangle/T}}{\sum_j e^{\langle N,C_j\rangle/T}},\qquad b=\sum_i w_i\,V_i .$$

$\langle N,C_i\rangle$ es el producto escalar, la suma de los productos coordenada a coordenada:
mide cuánto se parecen dos vectores. Para calcular
una regla, cada vecindario posible tiene su clave $C_i$; el valor $V_i$ es lo que la regla devuelve
en ese vecindario; y la consulta es la clave del vecindario actual. La temperatura $T$ fija cuán
marcada es la elección: a temperatura baja casi todo el peso va a la clave correcta. $b$ es la
**lectura**, lo que la atención devuelve.

Cada clave se parece a sí misma y algo a las demás. La **separación** $g$ es lo que, en el peor
caso, una clave se parece más a sí misma que a cualquier otra:

$$g=\min_i\Big(\langle C_i,C_i\rangle-\max_{j\ne i}\langle C_i,C_j\rangle\Big).$$

El ejemplo es el del volumen 7: tres celdas, con viva $=+1$ y muerta $=-1$, así que hay $m=8$
vecindarios, las ocho esquinas de un cubo. Con cada esquina dividida por $\sqrt3$ como clave, cada
clave se parece 1 a sí misma; dos esquinas que difieren en una celda se parecen $(1+1-1)/3=\tfrac13$,
y las demás, menos. Por lo tanto $g=1-\tfrac13=\tfrac23$.

**Lo que cambia para el lector:** dos números, la separación $g$ y la cantidad $m$ de vecindarios,
alcanzan para acotar el peso perdido.

## 3. Sortear un paso

Los pesos suman 1, así que se pueden usar como un sorteo: en cada paso, la celda toma el valor
$V_i$ que la regla da en un vecindario elegido al azar, con probabilidad $w_i$. Sea $V^\star$ el
valor correcto y $d(V_i,V^\star)$ una distancia entre valores fijada de antemano; para una celda, 0
si coinciden y 1 si no. Con esa distancia, la probabilidad de equivocarse es a lo sumo el peso que
no va a la clave correcta.

**Resultado 1 (la distancia de un paso).** La distancia promedio entre el valor sorteado y el
correcto es $\sum_i w_i\,d(V_i,V^\star)$, y es a lo sumo $d_{\max}\,(m-1)\,e^{-g/T}$, donde
$d_{\max}$ es la mayor distancia posible.

En el ejemplo, a $T=0{,}1$, la probabilidad de que una celda sorteada se equivoque es a lo sumo
$7\,e^{-20/3}\approx0{,}009$.

**Lo que cambia para el lector:** la versión sorteada de un paso está a una distancia calculable de
la regla dura, y esa distancia queda bajo una cota que decae como una exponencial de la separación sobre la
temperatura.

## 4. Un recorrido sorteado

Un autómata corre muchos pasos. En la versión sorteada, una celda equivocada queda en el tablero y
es lo que lee el paso siguiente, así que los errores se acumulan: después de $s$ pasos, cada celda
lleva hasta $s$ ocasiones de haberse equivocado.

**Resultado 2 (el recorrido).** En un tablero de $L$ celdas, si cada celda sortea su valor por
separado, la cantidad promedio de celdas en que el recorrido sorteado difiere del exacto, sumada
sobre todos los pasos con un descuento $\mu<1$ por paso, de modo que el paso $s$ cuenta con peso
$\mu^s$, es a lo sumo

$$\frac{\mu}{(1-\mu)^2}\,L^2\,(m-1)\,e^{-g/T},$$

y tiende a cero cuando la temperatura baja.

El descuento hace finita la suma. Un factor $L$ es la cantidad de celdas que pueden diferir; el otro
viene de la probabilidad de que el tablero ya se haya apartado, que crece a lo sumo
$L(m-1)e^{-g/T}$ por paso. Esa probabilidad crece con el número de pasos, y de ahí el factor
$\mu/(1-\mu)^2$.

En el ejemplo, con 100 celdas y $\mu=\tfrac12$, el máximo posible de la suma es 100: en el paso 0
los dos tableros coinciden, y desde el paso 1 pueden diferir en las cien celdas. La cota vale 178 a
$T=0{,}1$, por encima de ese máximo, y no informa; a $T=0{,}05$ vale 0,23. A $T=0{,}1$ cada paso
sorteado ya equivoca, en promedio, hasta 0,89 celdas del tablero.

**Lo que cambia para el lector:** redondear conserva la regla para siempre por debajo de una
temperatura; sortear la aparta poco en promedio, con una cota de cuánto se acumula que sólo informa a
temperatura baja.

## 5. Una red entrenada

Un **transformador** es una red hecha de capas; en cada capa, varias **cabezas** de atención leen la
secuencia en paralelo. LifeGPT es un transformador entrenado por Berkovich y Buehler (2025) para
jugar a la Vida, con parámetros públicos. El tablero entra como una secuencia de celdas, y la red
tal como se entrenó corresponde a $T=1$.

No calcula la regla como la sección 2: la reparte entre muchas cabezas y capas. Pero algunas de sus
cabezas recogen cada una el estado de una celda vecina. En una cabeza, cada posición anterior de la
secuencia es una clave posible; la correcta es la de la celda vecina, y las demás son sus
**rivales**. Calentar una cabeza es dividir todos sus puntajes, los productos $\langle N,C_i\rangle$,
por $T$.

**Resultado 3 (una cota para cada celda).** Si la clave correcta tiene $r$ rivales y su puntaje
supera al mayor de ellos por una ventaja $h$, con $T\ln r\le h$ la clave correcta conserva al menos
la mitad del peso: pesa al menos tanto como todas sus rivales juntas.

Tiene la forma de la cota del Resultado 1, leída en una sola celda. La ventaja $h$ hace el papel de la separación
$g$, y los $r$ rivales el de los $m-1$ vecindarios incorrectos: el peso perdido es a lo sumo
$r\,e^{-h/T}$ veces el de la clave correcta, y $T\ln r\le h$ es justo la condición para que ese
cociente no pase de 1.

En LifeGPT cada celda tiene más de mil rivales. Calculada celda por celda, con su propia ventaja $h$
y su propio $r$, la temperatura que la cota garantiza tiene una mediana por cabeza de entre 0,24 y
0,88.

**La medición.** La temperatura en que la clave correcta pierde de verdad la mitad del peso, medida
celda por celda sobre los parámetros públicos, tiene una mediana por cabeza de entre 1,25 y 2,3. La
exactitud de la red, la fracción de celdas que predice bien, cae en esa misma ventana al subir la
temperatura de todas sus cabezas:

| Temperatura | Exactitud |
|---|---|
| hasta 1,25 | 0,998 o más |
| 1,5 | 0,94 |
| 2,0 | 0,73 |
| 3 o más | entre 0,65 y 0,67 |

La cota es suficiente: en ninguna celda supera la temperatura medida, y queda por debajo de la
ventana. Dice dónde la red está segura, no dónde se rompe. Enfriar no la daña; calentarla baja la
exactitud en la misma ventana en que las cabezas pierden la mitad de su peso.

**Lo que cambia para el lector:** la ventaja de cada celda da una zona segura, y la medición ubica
el borde real más arriba.

## 6. Trabajo previo

Que la atención blanda simule atención dura con una temperatura atada a la menor diferencia entre
puntajes es de Yang, Strobl, Chiang y Angluin (2024, arXiv:2412.09925); las cotas de este volumen
dependen de esa misma diferencia, $g$ o $h$. Las métricas de bisimulación, distancias entre los
estados de un proceso de decisión de Markov que descuentan los pasos futuros como el Resultado 2, son
de Ferns, Panangaden y Precup (2004, *Proceedings of UAI*, 162–169, arXiv:1207.4114): versión cuantitativa de la
bisimulación probabilística de Larsen y Skou (1991, *Information and Computation* 94(1), 1–28,
doi:10.1016/0890-5401(91)90030-6). LifeGPT es de J. A. Berkovich y M. J. Buehler (2025, *npj
Artificial Intelligence* 1, 23, doi:10.1038/s44387-025-00014-w).

Lo que este volumen agrega: la cota sobre un recorrido sorteado entero, y la medición de la ventana
en que se rompe una red entrenada, junto a la temperatura que la cota garantiza en las mismas celdas.

## 7. Alcance

Las cotas valen para toda regla y por eso son conservadoras para una regla dada. El recorrido
sorteado supone que las celdas sortean por separado, un supuesto agregado al modelo y no una
consecuencia de él. La medición de LifeGPT usa un solo conjunto de parámetros públicos; se reproduce
con ellos, y no dice cómo se comportarían otras redes entrenadas.

## 8. En el paper

Cada resultado tiene su enunciado en el paper, con su demostración. La marca ⊢ dice que esa
demostración está verificada por completo, con un programa que revisa demostraciones paso a paso:

| Resultado | En el paper |
|---|---|
| 1, la distancia de un paso | [Proposición 17][932ae7c9] ⊢ |
| 2, el recorrido sorteado | [Proposición 18][6a944442] ⊢ |
| 3, una cota para cada celda | [Proposición 1][b4d563a4] ⊢ |
| la medición de LifeGPT | [Apéndice F.6][46027b36] medición |

La medición de LifeGPT no es un teorema: el paper la da junto a la temperatura que la cota
garantiza en cada celda, y la garantía nunca supera la medición.

## Lo que sigue

El volumen 9, *Dos jugadores, una energía libre*, junta los dos hilos de la serie: la carrera de
reglas de los volúmenes 3 y 4, ahora con jugadores cuya conducta es una atención, como la del volumen 5, y que ajustan sus matrices,
y dos personas que se leen una a la otra. Lo que los volúmenes 3 y 4 dicen de la matriz que
mueve sus reglas no pasa solo a ese juego, y por eso es otro volumen. Se escribe cuando su resultado central esté demostrado entero.
Su pregunta es cuándo las dos comparten una sola energía libre, una cantidad que la atención misma
define y que, si sólo baja, no deja girar.

<!-- Referencias al paper: las genera analysis/doc_refs.py desde manuscript/result-ids.json; no editar a mano. -->
[46027b36]: paper.md#f6-el-puente-verificado-una-instancia-numérica-completa "ref:46027b36-5c2d-4296-a9e7-24d62fa085bc"
[6a944442]: paper.md#l3-el-grado-2-se-anula-en-el-límite-de-autómata-celular "ref:6a944442-c4ce-488f-9b12-f76cfeafdad0"
[932ae7c9]: paper.md#l3-el-grado-2-se-anula-en-el-límite-de-autómata-celular "ref:932ae7c9-744f-488e-b42d-017742047896"
[b4d563a4]: paper.md#23-un-caso-trabajado-conway-y-las-máquinas-celulares "ref:b4d563a4-f4b6-4e96-a42d-92019cee816d"
