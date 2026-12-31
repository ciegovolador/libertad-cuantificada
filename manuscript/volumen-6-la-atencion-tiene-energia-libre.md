---
id: e4265d85-4e17-4e2e-84b0-a7c0f9b881cb
title: "La atención tiene energía libre"
series: "Libertad cuantificada y reglas de autómatas — volumen 6"
lang: es
---

## Resumen

Una persona reparte su atención entre lo que la rodea y actúa según eso, una y otra vez. ¿Llega
a un punto de asiento, un estado donde deja de moverse, o se aleja sin parar? Este volumen responde con una cantidad que la
propia atención define, su energía libre: un número que, en un caso, sólo baja, y en el otro,
sólo sube. Cuál de los dos casos ocurre lo decide un solo objeto, el **lazo**: lo que
la persona lee del entorno, compuesto con lo que obtiene de él. El lazo existe cuando lo que obtiene de
cada región es lineal en su clave.

Si el lazo disipa, es decir, empuja
siempre hacia atrás, la persona llega a su punto de asiento, con un tamaño de paso que se calcula y
lo garantiza; con un paso mayor puede no llegar. Si el lazo expande, ninguna trayectoria
se acerca. Y la condición tiene recíproca: si el lazo expande en alguna dirección, hay una disposición
de las regiones del entorno en la que el punto de asiento se vuelve inestable.

## De dónde viene

El volumen 5 cerró el juego de reglas. Este vuelve a una sola persona y a la pregunta del volumen 2,
si un desplazamiento se apaga o crece, ahora para toda trayectoria, cerca o lejos. La sección 2
define lo que hace falta: se puede leer solo.

## 1. La pregunta

Una persona mira lo que la rodea, da más peso a lo que más se parece a lo que busca y se mueve en
esa dirección: ese movimiento es su **conducta**. Después mira de nuevo desde donde quedó. La pregunta es si esa repetición termina
en un **punto de asiento**, un estado donde la conducta es nula y la persona ya no se mueve, o si
la aleja de todo punto de asiento. Ese punto no es la nada: aquí el estado es una posición frente a las
regiones, y su origen es sólo el centro de las claves. Volver a él es conservarse, no desaparecer, la
primera interpretación del volumen 2.

## 2. La atención

La atención de un modelo de lenguaje funciona así. Una **consulta** describe lo
que se busca. Cada región del entorno tiene una **clave**, que dice cómo se la reconoce, y un
**valor**, que dice qué aporta si se la elige. La atención compara la consulta con cada clave, da
más peso a las claves que más se parecen, y devuelve el promedio de los valores con esos pesos. La
serie modela así la conducta de una persona.

Es la forma que la serie le da a la fórmula de Kurt
Lewin (1936, *Principles of Topological Psychology*, doi:10.1037/10019-000), la conducta como función de la persona y de su entorno. El parecido entre consulta y clave hace de valencia; por eso el mismo entorno, leído
por otra persona, da otro campo. Los pesos, que suman uno, miran sólo lo presente: es la
contemporaneidad de Lewin.

En fórmulas, con estado $p$, consulta $W_q\,p$, claves $C_i$, valores $V_i$ y una temperatura
$T>0$:

$$w_i=\frac{e^{\langle W_qp,\,C_i\rangle/T}}{Z},\qquad Z=\sum_j e^{\langle W_qp,\,C_j\rangle/T},
\qquad b=\sum_i w_i\,V_i,\qquad p\leftarrow p+\eta\,b .$$

$\langle\cdot,\cdot\rangle$ es el producto escalar: mide cuánto se parecen dos vectores. A
temperatura baja casi todo el peso va a la clave que más se parece; a temperatura alta los pesos se
emparejan. La conducta $b$ se suma al estado con un paso $\eta$, y ese
desplazamiento es la locomoción de Lewin. Con $N=W_qp$, lo que la persona necesita, las claves como sus
condiciones y los valores como lo que quiere de cada región, $b$ se escribe como el cociente
$(V\cdot N)/C$: lo que uno quiere y necesita, repartido sobre sus condiciones.

Este volumen trata un caso, con cuatro condiciones:

- una persona sola, con regiones que no se mueven;
- valores que leen la clave: $V_i=W_v\,C_i$, la misma región vista por una segunda matriz;
- una matriz de consulta $W_q$ invertible: dos estados distintos dan consultas distintas, y toda
  consulta sale de algún estado;
- claves que rodean al origen: una bola alrededor del origen cabe dentro de la figura que forman.
  Eso asegura que exista un punto donde la conducta se anula.

## 3. Un ejemplo en una dimensión

Dos regiones, con claves $+1$ y $-1$. La consulta es el propio estado $p$, la temperatura es 1 y el
valor de cada región es $c$ veces su clave. Los pesos son $e^{p}$ y $e^{-p}$, normalizados, y la
conducta es

$$b=c\,\tanh p .$$

$\tanh p$ va de $-1$ a $+1$: es el promedio de las claves bajo los pesos. Lo que la consulta lee, compuesto
con lo que el valor devuelve, es el **lazo**; en este ejemplo es el número $c$. Con $c=-1$ la conducta empuja hacia el origen; con $c=+1$, lo aleja.

**Lo que cambia para el lector:** un solo número, $c$, separa a una persona que vuelve de una que
se va, siempre que el paso sea chico.

## 4. La energía libre

La **energía libre** es $F=\ln Z$, el logaritmo de la suma de los pesos sin normalizar: mide
cuánto parecido total encuentra la consulta. Es la energía libre de la física, $-T\ln Z$, sin el
factor $T$ y con el signo cambiado. Su derivada respecto de la consulta es el promedio de las claves
bajo los pesos, dividido por $T$. En el
ejemplo, $F(p)=\ln(2\cosh p)$, y su valor más bajo, $\ln 2$, está en el origen.

En general, el lazo es la matriz $W_{qv}=W_q\,W_v$, y a lo largo de la repetición la energía libre
cambia según él.

**Resultado 1 (cómo cambia la energía libre).** Con pasos muy chicos, en el límite de tiempo
continuo, la energía libre cambia a la tasa

$$\dot F=\tfrac1T\,\bar C^{\top}\,W_{qv}\,\bar C ,$$

donde $\bar C$ es el promedio de las claves bajo los pesos y el punto sobre $F$
indica su tasa de cambio.

En el ejemplo, $\dot F=c\tanh^2 p$: con $c<0$ la energía libre sólo baja; con $c>0$, sólo sube.

**Lo que cambia para el lector:** el signo del lazo decide hacia dónde va la energía libre, y con
ella la persona.

## 5. Lazo que disipa: la persona llega

$z^\top W_{qv}\,z$ es el producto escalar de $z$ con $W_{qv}z$: dice si la respuesta a un movimiento
en la dirección $z$ apunta hacia adelante o hacia atrás. El lazo **disipa** cuando, en toda
dirección $z$ distinta de cero, $z^\top W_{qv}\,z<0$: la respuesta siempre empuja hacia atrás. En el ejemplo, eso es $c<0$.
La condición mira sólo la parte simétrica del lazo, $\tfrac12(W_{qv}+W_{qv}^\top)$: la
antisimétrica, $\tfrac12(W_{qv}-W_{qv}^\top)$, da $z^\top(\cdot)z=0$ en toda dirección. El signo es el opuesto al del volumen 5
porque acá la conducta se suma al estado, y allá las reglas se movían en contra de $J$.

Sea $\kappa$ cuánto disipa como mínimo, el
menor valor de $-z^\top W_{qv}z$ con $z$ de largo 1; sea $\lVert W_{qv}\rVert$ cuánto puede agrandar
un vector, y $R_C$ el largo de la clave más larga.

**Resultado 2 (convergencia).** Si el lazo disipa, existe un punto de asiento, y en el límite de
tiempo continuo toda trayectoria llega a él; por lo tanto es el único. En la repetición con paso $\eta$, la llegada está garantizada,
a velocidad geométrica, cuando

$$\frac{\eta}{T}<\min\Big\{\frac{\kappa}{2\lVert W_{qv}\rVert^2R_C^2},\ \frac1{2\lVert W_{qv}\rVert R_C^2}\Big\}.$$

En el ejemplo, con $c=-1$: $\kappa=1$, $\lVert W_{qv}\rVert=1$, $R_C=1$, y el umbral es
$\eta<\tfrac12$. Con $\eta=\tfrac14$, desde $p=2$, el estado baja a 1,76, 1,52, 1,30, 1,08… y a los
veinte pasos está en 0,014; la energía libre baja en cada paso, de 2,02 hacia $\ln 2\approx0{,}69$.

El umbral garantiza; no marca el límite. En el ejemplo la llegada está garantizada hasta $\eta<2$, y
pasado 2 el origen repele: cerca de él, cada paso multiplica la distancia por $\eta-1>1$. Con $\eta=3$
el estado salta de un lado al otro del origen, $1\to-1{,}28\to1{,}29\to-1{,}29\to\dots$, y no llega nunca.

**Lo que cambia para el lector:** un lazo que disipa garantiza la llegada, y el umbral dice qué
pasos son seguros.

## 6. Lazo que expande: nadie se acerca

El lazo **expande** cuando $z^\top W_{qv}\,z>0$ en toda dirección $z$ distinta de cero. En el
ejemplo, $c>0$: los valores apuntan para el mismo lado que las claves.

**Resultado 3 (alejamiento).** Si el lazo expande, la energía libre sube en cada paso en que el
promedio de las claves no es cero. Y con menos, si el lazo no empuja hacia atrás en ninguna dirección, $z^\top W_{qv}z\ge0$ para
todo $z$, ninguna trayectoria del estado
que arranque fuera del punto de asiento se le acerca. Su distancia queda acotada por debajo, para todo paso $\eta$.

En el ejemplo, con $c=+1$ y $\eta=\tfrac14$, desde $p=0{,}1$ el estado sube a 0,12, 0,16, 0,19… y
desde $p=-0{,}1$ baja simétricamente.

Cerca de un punto de asiento, la **repetición linealizada** reemplaza la repetición por su
aproximación lineal; un **autovalor** suyo es el factor por el que multiplica, cada paso, alguna
dirección que devuelve sobre sí misma.

**Resultado 4 (valores iguales a las claves).** Supóngase que la consulta es el estado mismo, que los valores son las claves o se apartan de ellas menos que una tolerancia explícita, y que los valores suman cero. Bajo esas condiciones, el origen es un punto de asiento, y todo autovalor de la repetición linealizada ahí tiene tamaño mayor
que 1: toda dirección se agranda.

La tolerancia se lee en las claves: cuánto se reparten en la dirección en que menos se reparten,
dividido por el largo de la clave más larga. Es una tolerancia sobre los valores, no un radio alrededor del origen.

**Lo que cambia para el lector:** cuando la consulta es el propio estado, una atención que devuelve
lo mismo que reconoce empuja a la persona lejos de su punto de asiento.

## 7. La recíproca

Entre disipar en toda dirección y expandir en toda dirección hay lazos mixtos. Un lazo **expande en
alguna dirección** si $z^\top W_{qv}z>0$ para algún $z$.

**Resultado 5 (recíproca).** Si el lazo expande en alguna dirección, existe una disposición de las
claves, que cumple las condiciones de la sección 2, cuyo punto de asiento es inestable: la
repetición linealizada tiene ahí una dirección que se agranda.

En el lenguaje del volumen 2, volver al punto de asiento es seguir siendo uno mismo. A diferencia del
criterio de aquel volumen, los Resultados 2 y 3 valen lejos del punto, no sólo cerca.

El punto de asiento es el cuasi-equilibrio de Lewin del volumen 2, ahora para toda trayectoria. Y la
rigidez del volumen 3 no lo cambia. Si la persona arrastra una copia lenta de sí misma y el lazo disipa,
en el límite de tiempo continuo las dos vuelven juntas a él, con cualquier rigidez.

**Lo que cambia para el lector:** para que la llegada no dependa del entorno, el lazo tiene que
disipar en todas las direcciones, y el paso tiene que ser seguro.

## 8. Trabajo previo

Que el logaritmo de la suma de los pesos sea parte de la energía de la atención es de Ramsauer y
otros (2020, arXiv:2008.02217), que también hacen pasar los valores por la clave. Su actualización,
la de las redes de Hopfield, reemplaza el estado por la conducta, y con valores iguales a las claves
converge. Este volumen suma la conducta al estado, y ahí, con la consulta igual al estado y valores
iguales a las claves, la persona se aleja (Resultado 4): la diferencia entre reemplazar y sumar es la que decide.

La autoatención como sistema de partículas, con estructura de gradiente bajo hipótesis de simetría,
es de Geshkovski, Letrouit, Polyanskiy y Rigollet. Está en *Advances in Neural Information Processing Systems* 36 (2023, doi:10.52202/075280-2493, arXiv:2305.05465) y en *Bulletin of the American Mathematical Society* 62(3) (2025, doi:10.1090/bull/1863). Ahí todas las fichas se mueven; aquí, una consulta
frente a claves fijas. El lazo $W_qW_v$ compone el circuito consulta–clave con el de valor–salida de Elhage, Nanda, Olsson
y otros (2021, *A mathematical framework for transformer circuits*,
transformer-circuits.pub/2021/framework/index.html).

La forma de la convergencia, parte simétrica definida negativa y antisimétrica libre, es la de las
redes de operador monótono (Winston y Kolter, 2020, arXiv:2006.08591), entre los modelos de
equilibrio profundo (Bai, Kolter y Koltun, 2019, arXiv:1909.01377). La energía libre
variacional de Friston (2010, doi:10.1038/nrn2787) acota la de la física para un modelo generativo.

Lo que este volumen agrega, en ese caso: para la atención *softmax*, el logaritmo de la suma de los
pesos como certificado, el umbral del paso explícito, y la recíproca sobre las configuraciones.

## 9. Alcance

Una persona sola, con regiones quietas, valores que leen la clave y una consulta que no pierde
información. Si las regiones son el estado de otra persona que también se mueve, el criterio no se
traslada solo. Si el valor no pasa por la clave, la energía libre no tiene por qué bajar. El borde,
un lazo que no expande en ninguna dirección pero tampoco disipa en todas, no está decidido. Los resultados 4 y 5 hablan de la repetición
linealizada; el 3, de toda trayectoria.

## 10. En el paper

Cada resultado tiene su enunciado en el paper, con su demostración. La marca ⊢ dice que esa
demostración está verificada por completo, con un programa que revisa demostraciones paso a paso:

| Resultado | En el paper |
|---|---|
| la conducta como $(V\cdot N)/C$, lo que uno quiere y necesita sobre sus condiciones (sección 2) | [Observación 1][4190e4b7] ⊢, [Definición 2][35dbd699] ⊢ |
| 1, cómo cambia la energía libre | [Proposición 24][f642847a] ⊢ |
| 2, existencia y llegada geométrica, con paso | [Proposición 24][f642847a] ⊢ |
| 2, llegada en tiempo continuo | [Proposición 24][f642847a] ⊢ |
| 2, la llegada del ejemplo con $\eta<2$ | [Observación 11][4b1f7844] ⊢ |
| 3, la energía libre sube | [Proposición 24][f642847a] ⊢ |
| 3, ninguna trayectoria del estado se acerca | [Proposición 24][f642847a] ⊢ |
| 4, valores iguales a las claves | [Observación 8][b99e3869] ⊢ |
| 5, recíproca | [Proposición 24][f642847a] ⊢ |
| la copia lenta, con cualquier rigidez, en tiempo continuo (sección 7) | [Proposición 24][f642847a] ⊢ |

## Lo que sigue

El volumen 7 se queda con una sola aplicación de la atención y la aplica a otra cosa: la regla de un
autómata celular. Pregunta cuánto cambia lo que la regla devuelve cuando se empuja lo que lee.

<!-- Referencias al paper: las genera analysis/doc_refs.py desde manuscript/result-ids.json; no editar a mano. -->
[35dbd699]: paper.md#21-el-campo-y-la-conducta "ref:35dbd699-649e-49cc-9e73-bf265112f2d8"
[4190e4b7]: paper.md#21-el-campo-y-la-conducta "ref:4190e4b7-2f98-4bd1-ac26-b6b13b51217c"
[4b1f7844]: paper.md#k13-verificación-de-las-cuatro-hipótesis-del-puente-para-la-atención-softmax "ref:4b1f7844-c6a8-4250-b496-4c4e29ea34e4"
[b99e3869]: paper.md#k13-verificación-de-las-cuatro-hipótesis-del-puente-para-la-atención-softmax "ref:b99e3869-09ce-4f8d-ba3b-529d945548de"
[f642847a]: paper.md#k13-verificación-de-las-cuatro-hipótesis-del-puente-para-la-atención-softmax "ref:f642847a-f06b-420c-9f9a-ce45ff377422"
