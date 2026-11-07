---
id: 8b1b0f28-0d38-419a-ad40-24271dac97b1
title: "Empujar una regla"
series: "Libertad cuantificada y reglas de autómatas — volumen 6"
lang: es
---

## Resumen

La fórmula de atención de los modelos de lenguaje, aplicada a la regla de un autómata celular
como el Juego de la Vida, devuelve una versión borrosa de la regla. Este volumen mide esa
versión y la empuja: mueve lo que la regla lee, con la regla fija, y mide cuánto cambia lo que
devuelve. Cuatro resultados lo sostienen, todos demostrados y verificados paso a paso en el paper. La temperatura agrega a la regla un ruido con nombre propio, el
operador de ruido; a temperatura cero, la regla vuelve intacta. La
respuesta a un empujón es la derivada discreta de la regla, cuánto cambia al dar vuelta un bit,
vista a través de ese ruido. Y, conocida la temperatura,
fijar un solo bit en sus dos valores alcanza para conocer esa respuesta.

## De dónde viene

El volumen 5 siguió la atención en el tiempo: lo que devuelve, sumado al estado una y otra vez, y
cuándo esa repetición llega a un punto de asiento. Este volumen se queda con lo que la atención
devuelve una sola vez y lo aplica a otra cosa, la regla de un autómata. La sección 2 repite todo lo que hace falta del
volumen 5, así que este volumen se puede leer solo.

## 1. La pregunta

Un **autómata celular** es un tablero de celdas, cada una viva o muerta. En cada paso, cada celda
toma el valor que una regla fija da a su **vecindario**: ella y sus vecinas. La regla lee un
vecindario y devuelve un valor.

En los volúmenes 3 y 4 «regla» nombraba otra cosa: un número que un jugador suma a su respuesta.
Acá la regla es la respuesta entera, una tabla con el valor que devuelve cada vecindario. La pregunta de este volumen es cuánto
cambia lo que la regla devuelve cuando cambia lo que lee. En esta serie, medir una libertad es
empujar y observar la respuesta, porque mirar en reposo no alcanza: un valor en un punto no dice
nada de la pendiente. Este volumen aplica ese principio a una regla.

En general, empujar con dos intensidades da la pendiente promedio entre ellas, que coincide con la
verdadera en algún punto intermedio que nadie observa (es el teorema del valor medio). El error depende de
una curvatura desconocida. Acá ese error desaparece, porque el empujón más chico posible es
cambiar un bit, y la forma en que la respuesta depende de ese bit es conocida.

**Lo que cambia para el lector:** «qué permite una regla» pasa a ser una cuenta sobre la
respuesta a un empujón.

## 2. La lectura

La atención de un modelo de lenguaje funciona así. Una **consulta** describe lo que se busca. Cada
candidato tiene una **clave**, que dice cómo se lo reconoce, y un **valor**, que dice qué aporta si
se lo elige. La atención compara la consulta con cada clave, da más peso a las claves que más se
parecen, y devuelve el promedio de los valores con esos pesos. Este volumen usa esos tres nombres,
consulta, clave y valor.

En fórmulas, con consulta $N$ (el volumen 5 la escribía $W_q\,p$), claves $C_i$, valores $V_i$ y una **temperatura** $T>0$:

$$w_i := \frac{e^{\langle N,C_i\rangle/T}}{\sum_j e^{\langle N,C_j\rangle/T}},\qquad b := \sum_i w_i\,V_i .$$

$\langle N,C_i\rangle$ es el producto escalar: mide cuánto se parecen la consulta y la clave. La
temperatura fija cuán marcada es la elección, o cuánta **duda** tiene: a temperatura baja casi todo el peso va a la clave
que más se parece; a temperatura alta los pesos se emparejan. Es el modelo de elección logit de la
economía y la distribución de Boltzmann de la física. $b$ es la **lectura**; el volumen 5 la
llamó conducta, porque allí movía a una persona.

Qué se hace después con $b$ es otra elección. Un modelo de lenguaje la suma al estado con un paso
$\eta$, $p\leftarrow p+\eta\,b$; un autómata reemplaza el valor de la celda, $p\leftarrow b$.
En el volumen 5 esa elección decidía la dinámica; acá no importa, porque todo es sobre una sola
lectura.

**Lo que cambia para el lector:** la atención es un promedio pesado por parecido, y la
temperatura regula cuánto se reparte el peso.

## 3. Una regla de tres celdas

Una celda y sus dos vecinas forman un vecindario de tres bits. Con los bits escritos como $+1$
(viva) y $-1$ (muerta), cada vecindario es un punto $x=(x_1,x_2,x_3)$ con coordenadas $\pm1$: hay
ocho, y son las ocho esquinas de un cubo. La regla dice qué valor devuelve cada esquina. Dos
ejemplos acompañan todo el volumen:

- la **mayoría**: devuelve el valor que tienen al menos dos de las tres celdas;
- la **regla 90**: viva si exactamente una de las dos vecinas está viva, es decir $-x_1x_3$ (90 es
  su número en la numeración de Wolfram).

El Juego de la Vida es lo mismo con nueve celdas, la celda y sus ocho vecinas en una cuadrícula:
$2^9=512$ esquinas. Una celda muerta nace si tiene exactamente tres vecinas vivas; una viva sigue
viva si tiene dos o tres.

Sea $n$ el número de celdas de un vecindario. El ejemplo del volumen 5, un estado real $p$ con dos
claves, $+1$ y $-1$, temperatura 1 y valores $c$ veces la clave, tenía conducta $c\tanh p$: es esto
mismo con $n=1$, una regla que devuelve $c$ veces el bit y la consulta $a=p$, un número real.

La atención lee la regla así. Los candidatos son
las esquinas, y la clave de cada esquina es la esquina dividida por $\sqrt n$, para que mida 1. El
valor es lo que la regla, $\varphi$, devuelve en ella, y la consulta es la clave del vecindario
actual: si $a$ es esa esquina, la consulta es $N=a/\sqrt n$. Lo que sigue vale también para $a$
real cualquiera, no sólo una esquina. Con $\tau:=1/(nT)$, la inversa de la temperatura por celda, los pesos quedan

$$w_x\;\propto\;\exp\big(\tau\,\langle a,x\rangle\big)=\prod_{l=1}^n e^{\,\tau\,a_l x_l}.$$

Ese producto tiene una interpretación directa: bajo estos pesos, los $n$ bits son monedas
independientes, y el bit $l$ vale en promedio $\tanh(\tau\,a_l)$. La lectura $b$ es el valor promedio
de la regla al tirar esas monedas.

Toda regla de bits es una suma de productos de bits, de una sola manera. La mayoría, por ejemplo,
es

$$\mathrm{Maj}(x)=\tfrac12(x_1+x_2+x_3)-\tfrac12\,x_1x_2x_3 .$$

Cada producto de bits elegidos, $\chi_U(x)=\prod_{l\in U}x_l$, se llama **carácter**, y su
coeficiente se escribe $\hat\varphi(U)$.

$\mathbb E_a$ y $\mathrm{Cov}_a$ son el promedio y la covarianza bajo los pesos que da $a$.

**Resultado 1 (la temperatura es un operador de ruido).** Para todo $a$,

$$\mathbb E_a[\chi_U]=\prod_{l\in U}\tanh(\tau\,a_l).$$

Cuando $a$ es una esquina, eso es $\sigma^{|U|}\chi_U(a)$ con $\sigma:=\tanh\tau$, la **correlación** entre el bit sorteado y el de
la consulta, y la lectura es

$$b=\sum_U\hat\varphi(U)\,\sigma^{|U|}\,\chi_U(a)=(\mathsf R_\sigma\varphi)(a).$$

$\mathsf R_\sigma$ es el **operador de ruido** del análisis de funciones booleanas: voltear cada bit
al azar con probabilidad $(1-\sigma)/2$ y promediar la regla. Cada carácter se encoge según cuántos
bits tiene. Cuando $T\to0$, $\sigma\to1$, no se voltea nada, y la lectura devuelve la regla: el
autómata es el límite de temperatura cero de la atención.

**Lo que cambia para el lector:** subir la temperatura es voltear bits al azar antes de aplicar
la regla, y la cuenta se hace carácter por carácter.

## 4. El empujón

Empujar es mover una coordenada de la consulta, $a_l$, con las demás quietas, y medir cuánto se
mueve la lectura. Lo que cambia la regla al cambiar el bit $l$ es su **derivada discreta**:

$$D_l\varphi(x):=\tfrac12\big[\varphi(x\text{ con }x_l=1)-\varphi(x\text{ con }x_l=-1)\big].$$

En la regla 90, $D_1$ da $-x_3$: lo que devuelve depende del bit 1 con el signo que pone el bit
3. En la mayoría, $D_1$ vale 1 cuando las otras dos celdas discrepan y 0 cuando coinciden.

**Resultado 2 (la respuesta es una covarianza).** Para todo $a$,

$$\frac{\partial b}{\partial a_l}=\tau\;\mathrm{Cov}_a(\varphi,\,x_l).$$

La respuesta de la lectura a un empujón es cuánto varían juntos la regla y el bit empujado, bajo
los pesos. Es la forma que toma acá una identidad general de la atención: la derivada de un promedio bajo sus
pesos es una covarianza. Es el paso siguiente al del volumen 5, donde la derivada de $\ln Z$
respecto de la consulta era el promedio de las claves, dividido por $T$.

**Resultado 3 (la covarianza es la derivada discreta con ruido).** Cuando la consulta es una
esquina,

$$\frac{\partial b}{\partial a_l}=\tau\,(1-\sigma^2)\,\big(\mathsf R_\sigma D_l\varphi\big)(a).$$

Los caracteres que no contienen al bit $l$ no varían con él, así que sólo cuenta la parte de la
regla que lo contiene, y esa parte es la derivada discreta.

**Lo que cambia para el lector:** lo que una regla deja hacer en la dirección de un bit es su
derivada discreta en ese bit, vista a través del mismo ruido.

## 5. Fijar un bit en sus dos valores

El empujón infinitesimal no se observa. Lo que sí se puede hacer es fijar el bit $l$ de la
consulta en $+1$ y en $-1$, con el resto quieto, y leer la diferencia.

**Resultado 4 (la diferencia determina la respuesta).** Para todo $a$,

$$\tanh\tau\;\cdot\;\frac{\partial b}{\partial a_l}\;=\;\tau\,\big(1-\tanh^2(\tau\,a_l)\big)\cdot
\frac{b(a_l=1)-b(a_l=-1)}{2}.$$

Cuando $a$ es una esquina, el factor que relaciona las dos cosas es $\tau(1-\sigma^2)/\sigma$, el
mismo para todos los bits. Acá no hace falta el teorema del valor medio: la lectura depende del bit
$l$ a través de una función conocida, $\tanh(\tau\,a_l)$, y esa función fija la relación exacta entre
la diferencia y la derivada.

Un ejemplo con números: la paridad de dos bits, $\varphi=x_1x_2$, en la esquina $a=(1,-1)$. Su
derivada discreta en el bit 1 es $x_2$, que en esa esquina vale $-1$, y la respuesta es
$-\tau(1-\sigma^2)\sigma$, distinta de cero a toda temperatura. Con $\tau=1$, $\sigma\approx0{,}76$ y la
respuesta vale $-0{,}32$.

**Lo que cambia para el lector:** conocida la temperatura, fijar un bit en sus dos valores y restar
alcanza para conocer la respuesta de la lectura a un empujón.

## 6. Trabajo previo

La reducción exacta de un autómata celular a una red neuronal es de Gilpin (2019, *Physical
Review E* 100, 032402, doi:10.1103/PhysRevE.100.032402), con redes convolucionales; este volumen
usa la misma forma de teorema con atención.

Que la atención blanda simule atención dura al bajar
la temperatura es de Yang, Strobl, Chiang y Angluin (2024, arXiv:2412.09925). El operador de ruido
y la derivada discreta son los del análisis de funciones booleanas (O'Donnell, *Analysis of Boolean
Functions*, 2014, doi:10.1017/CBO9781139814782; arXiv:2105.10386).

Lo que este volumen agrega es el puente: la atención con claves en las esquinas del cubo es, en las
esquinas, el operador de ruido, y para toda consulta, un sorteo de monedas independientes; y la respuesta de esa lectura a un empujón es la derivada
discreta con ruido, determinada por fijar un bit en sus dos valores.

## 7. Alcance

El volumen trata una sola lectura, no una dinámica en el tiempo, y no dice todavía cuándo
redondear la lectura devuelve la regla; eso, también a lo largo del tiempo, es el tema del volumen 7.

## 8. En el paper

Cada resultado tiene su enunciado en el paper, con su demostración. La marca ⊢ dice que esa
demostración está verificada por completo, con un programa que revisa demostraciones paso a paso:

| Resultado | En el paper |
|---|---|
| 1, factorización para toda consulta | [Observación 16][d69b169c] ⊢ |
| 1, operador de ruido en las esquinas | [Proposición 21][63d1f692] ⊢ |
| 1, límite de temperatura cero (claves unitarias distintas, como las del cubo) | [Proposición 16][4cc3f233] ⊢ |
| 2, respuesta como covarianza | [Observación 16][d69b169c] ⊢ |
| 3, derivada discreta con ruido | [Observación 16][d69b169c] ⊢ |
| 3, covarianza por carácter | [Observación 16][d69b169c] ⊢ |
| 4, fijar un bit en sus dos valores | [Observación 16][d69b169c] ⊢ |
| 4, ejemplo de la paridad | [Observación 16][d69b169c] ⊢ |

## Lo que sigue

El volumen 7 sigue con las reglas y la temperatura: cuánto calor aguanta la lectura antes de que,
redondeada, deje de devolver la regla, en un paso y en todos los que siguen, y para qué reglas se
sabe que eso aguanta cualquier temperatura.

<!-- Referencias al paper: las genera analysis/doc_refs.py desde manuscript/result-ids.json; no editar a mano. -->
[4cc3f233]: paper.md#l3-el-grado-2-se-anula-en-el-límite-de-autómata-celular "ref:4cc3f233-fedc-4cde-8247-31c484c1f32f"
[63d1f692]: paper.md#l4-robustez-incondicional-para-reglas-lineales "ref:63d1f692-786f-4cd6-8873-cb2f79a4a405"
[d69b169c]: paper.md#k13-verificación-de-las-cuatro-hipótesis-del-puente-para-la-atención-softmax "ref:d69b169c-9f5c-4d56-9a0a-14b19b4c7e3a"
