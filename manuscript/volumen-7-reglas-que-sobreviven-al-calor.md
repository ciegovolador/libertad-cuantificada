---
id: 46cbea25-a588-482f-a0d4-3013e5c1bd88
title: "Reglas que sobreviven al calor"
series: "Libertad cuantificada y reglas de autómatas — volumen 7"
lang: es
---

## Resumen

La regla de un autómata dice qué valor toma una celda según su vecindario, y la atención puede
calcularla: cada vecindario tiene una etiqueta, su clave, y la atención elige por parecido entre
etiquetas. Esa lectura de la regla se vuelve borrosa cuando sube la temperatura. Este volumen
mide cuánto calor aguanta antes de equivocarse. Para toda regla a la vez, la respuesta se organiza
alrededor de una cantidad: cuánto se distingue cada clave de las demás, la **separación**. Cuatro resultados lo
sostienen, demostrados y verificados paso a paso en el paper.

Con al menos dos valores posibles, la lectura recupera
toda regla cuando la temperatura tiende a cero si y sólo si la separación es positiva. Fuera de cero,
el error de un paso queda bajo una cota que decae como una exponencial de la separación sobre
la temperatura, y por debajo de
una temperatura explícita el redondeo devuelve la regla exacta, en todos los pasos.

Algunas reglas
aguantan cualquier temperatura y otras no; en tres familias la forma de la regla lo decide, y en
general la pregunta sigue abierta.

## De dónde viene

El volumen 6 leyó la regla de un autómata con atención: claves en las esquinas de un cubo, la regla
como valor, y la temperatura como lo que ablanda la elección. Mostró que la lectura es la regla
vista a través de un ruido, que encoge más a las partes de la regla que leen más celdas, y midió
cuánto responde esa lectura a un empujón. Este volumen pregunta cuándo esa lectura, redondeada,
devuelve la regla: cuánta temperatura aguanta cualquier regla,
con cualquier elección de claves, en un paso y en todos los que siguen. La sección 2 repite lo que
hace falta, así que este volumen se puede leer solo.

## 1. La pregunta

Un autómata celular es un tablero de celdas, cada una viva o muerta, que cambia por una regla fija:
el nuevo valor de cada celda depende sólo de su **vecindario**, ella y sus vecinas. La atención
puede calcular esa regla. Con la temperatura tendiendo a cero la calcula exacta; con temperatura,
la calcula borrosa. La pregunta es cuánta temperatura aguanta la lectura redondeada antes de
equivocarse, en un paso y cuando el autómata corre muchos.

**Lo que cambia para el lector:** la temperatura deja de ser un sí o un no y pasa a tener un precio
que se puede calcular.

## 2. La lectura

La atención compara una **consulta** con cada **clave**, da más peso a las claves que más se
parecen y devuelve el promedio de los **valores** con esos pesos:

$$w_i=\frac{e^{\langle N,C_i\rangle/T}}{\sum_j e^{\langle N,C_j\rangle/T}},\qquad b=\sum_i w_i\,V_i .$$

$b$ es la **lectura**, lo que la atención devuelve. $\langle N,C_i\rangle$ es el producto escalar,
la suma de los productos coordenada a coordenada: mide cuánto se parecen dos vectores. Para calcular una regla, cada vecindario posible tiene su
clave $C_i$; el valor $V_i$ es lo que la regla devuelve en ese vecindario; y la consulta es la clave
del vecindario actual. La temperatura $T$ fija cuán marcada es la elección: a temperatura baja casi
todo el peso va a la clave correcta. Con viva $=+1$ y muerta $=-1$, **redondear** es quedarse con el
signo de $b$: acierta si $b$ está a menos de 1 del valor correcto, la mitad de la distancia entre
$-1$ y $+1$.

El ejemplo es el del volumen 6: tres celdas, ocho vecindarios, las ocho esquinas de un cubo, y la
regla de la **mayoría**, que devuelve el valor que tienen al menos dos de las tres.

**Lo que cambia para el lector:** calcular una regla con atención es elegir, entre todos los
vecindarios, el que coincide con el actual.

## 3. La separación entre claves

Cada clave se parece a sí misma y algo a las demás. La **separación** $g$ es lo que, en el peor caso,
una clave se parece más a sí misma que a cualquier otra:

$$g=\min_i\Big(\langle C_i,C_i\rangle-\max_{j\ne i}\langle C_i,C_j\rangle\Big).$$

Con claves en las esquinas del cubo de tres celdas, divididas por $\sqrt3$ para que cada clave mida
1, cada clave se parece 1 a sí misma; dos esquinas que difieren en una celda se parecen $(1+1-1)/3=\tfrac13$, y las demás,
menos. Por lo tanto $g=\tfrac23$.

**Resultado 1 (la separación decide el límite).** Con al menos dos valores posibles, como viva y
muerta, la lectura recupera toda regla en el límite de temperatura cero si y sólo si $g>0$.
Cualquier familia de claves de largo 1 y distintas entre sí cumple $g>0$, sin necesidad de que
sean perpendiculares.

El «si y sólo si» habla de todas las reglas a la vez: una regla dada puede recuperarse aunque la
separación no sea positiva, por coincidencias entre sus valores.

**Lo que cambia para el lector:** para leer cualquier regla con atención hace falta que cada
vecindario se distinga de los demás, y la separación mide cuánto.

## 4. Un paso

Fuera de cero, la lectura se equivoca un poco. La cota del error decae con la separación.

**Resultado 2 (el error de un paso).** Con $m$ vecindarios y valores de tamaño a lo sumo
$V_{\max}$, la lectura difiere del valor correcto en a lo sumo

$$2\,V_{\max}\,(m-1)\,e^{-g/T}.$$

El redondeo no puede errar si el error queda por debajo de la mitad de la distancia entre dos
valores posibles. La temperatura que lo garantiza es aquella en que la cota del Resultado 2 cae por
debajo de esa mitad.

**Resultado 3 (la temperatura que garantiza la regla).** Si la regla devuelve al menos dos valores
distintos, los valores posibles están separados por al menos $\delta$ y
$T<T^\star=g\,/\ln\!\big(4V_{\max}(m-1)/\delta\big)$, el redondeo devuelve la regla exacta en todo
vecindario.

En el ejemplo, con valores $\pm1$, $\delta=2$ y $m=8$: $T^\star=\tfrac23/\ln 14\approx0{,}25$. A
$T=0{,}25$ la cota del error es 0,97, menor que 1, y el redondeo acierta.

Toda regla de celdas $\pm1$ es, de una sola manera, una suma de términos, cada uno un producto de
celdas con un coeficiente: los caracteres del volumen 6. Con estas claves el parecido $\langle N,C_i\rangle$ es una suma sobre celdas, así que el peso de
cada vecindario es un producto de un factor por celda: las celdas se sortean como monedas
independientes, y cada una coincide con la actual con probabilidad $(1+\sigma)/2$, donde
$\sigma=\tanh\tau$ y $\tau=1/(3T)$ es la inversa de la temperatura por celda. Cada término de la
regla que lee $k$ celdas queda multiplicado por $\sigma^k$: es el operador de ruido del volumen 6. La mayoría es
$\tfrac12(x_1+x_2+x_3)-\tfrac12x_1x_2x_3$, así que su lectura es

$$b=\tfrac12\sigma\,(x_1+x_2+x_3)-\tfrac12\sigma^3x_1x_2x_3 .$$

En el vecindario $(1,1,-1)$ y a $T=0{,}25$ eso da $\sigma\approx0{,}87$ y $b\approx0{,}76$: a 0,24 del valor correcto, 1. La cota
vale para toda regla y es conservadora: en ese vecindario $b=\tfrac12(\sigma+\sigma^3)$ es positiva a
toda temperatura, y la mayoría acierta siempre.

Como cada paso redondeado es exacto por debajo de $T^\star$, el recorrido redondeado coincide con el
del autómata en todos los pasos: el tablero redondeado de hoy es el del autómata, y lo que lee
mañana es lo mismo que lee el autómata.

**Lo que cambia para el lector:** por debajo de una temperatura que se calcula con la separación, la
lectura redondeada de cualquier regla es exacta, hoy y en todos los pasos que siguen.

## 5. Qué reglas aguantan cualquier temperatura

$T^\star$ vale para toda regla a la vez, y por eso es conservadora: la mayoría acierta en
$(1,1,-1)$ a toda temperatura. La lectura del ejemplo, término por término, dice para tres familias qué reglas aguantan
cualquier temperatura y cuáles no. Una regla está **balanceada** si devuelve $+1$ y $-1$ en el mismo
número de vecindarios.

**Resultado 4 (tres familias).** Con claves en las esquinas del cubo:
- una regla que es un solo término, un producto de $k$ celdas con su signo, como la **regla 90**,
  viva si exactamente una de las dos vecinas está viva, $-x_1x_3$, tiene lectura $\sigma^k$ veces la regla: el redondeo
  acierta a toda temperatura;
- una regla no balanceada y no constante falla a temperatura alta en algún vecindario cuyo valor
  es el minoritario;
- una regla **separable**, una celda por una función $\psi$ de las otras, falla a temperatura alta
  cuando $\psi$ no está balanceada ni es constante.

La Vida devuelve «viva» en 140 de sus 512 vecindarios: no está balanceada, y a temperatura alta
falla en algún vecindario que da «viva». Un ejemplo separable de tres celdas es
$x_1\cdot\mathrm{OR}(x_2,x_3)$. Su lectura es
$\sigma\,x_1\big(\tfrac12+\tfrac\sigma2x_2+\tfrac\sigma2x_3-\tfrac{\sigma^2}2x_2x_3\big)$, y en el
vecindario $(x_1,-1,-1)$ tiene el signo equivocado cuando $\sigma<\sqrt2-1$, es decir, a temperatura
alta.

La mayoría queda fuera de las tres familias: está balanceada, no es un solo término y no es
separable. Acierta a toda temperatura, y ningún resultado de este volumen lo explica; lo explica
uno de Weinberger y Shayevitz (Teorema 3.5): la mayoría de un número impar de celdas acierta a toda
temperatura.

**Lo que cambia para el lector:** si una regla aguanta cualquier temperatura se lee en sus
términos, y la Vida, por no estar balanceada, no la aguanta.

## 6. Trabajo previo

Que la atención blanda simule atención dura con una temperatura atada a la menor diferencia entre
puntajes es de Yang, Strobl, Chiang y Angluin (2024, arXiv:2412.09925): el umbral $T^\star$ de este
volumen depende de la misma cantidad, la separación. Las tres familias del Resultado 4 son de
Weinberger y Shayevitz (arXiv:1801.04103), leídas desde la atención. Que un solo término acierte a
toda temperatura es su Proposición 3.4. Que una regla no balanceada ni constante falle es su
resultado sobre funciones balanceadas o constantes. La falla de las separables es un corolario de su
Proposición 3.9.

Lo que este volumen agrega: la separación entre claves como condición necesaria y suficiente para leer
toda regla, una temperatura explícita bajo la cual el recorrido redondeado es exacto, y, para las tres
familias, el puente que las hace visibles desde la atención y un umbral explícito donde el resultado
original es existencial.

## 7. Alcance

Las cotas valen para toda regla y por eso son conservadoras para una regla dada. Qué reglas sobreviven a toda
temperatura, en general, sigue abierto: la clasificación completa no existe, y la mayoría, que
acierta siempre por el resultado de Weinberger y Shayevitz, es un
caso que ninguna de las tres familias cubre.

## 8. En el paper

Cada resultado tiene su enunciado en el paper, con su demostración. La marca ⊢ dice que esa
demostración está verificada por completo, con un programa que revisa demostraciones paso a paso:

| Resultado | En el paper |
|---|---|
| 1, la separación decide el límite, para toda regla | [Proposición 16][4cc3f233] ⊢ |
| 1, para una regla fija el «sólo si» falla | [Proposición 16][4cc3f233] ⊢ |
| 2, el error de un paso | [Proposición 16][4cc3f233] ⊢ |
| 3, la temperatura que garantiza la regla | [Proposición 16][4cc3f233] ⊢ |
| 3, el recorrido redondeado es exacto en todos los pasos | [Proposición 16][4cc3f233] ⊢ |
| 4, un solo término | [Proposición 21][63d1f692] ⊢ |
| 4, reglas no balanceadas | [Proposición 21][63d1f692] ⊢ |
| 4, reglas separables | [Corolario 6][681b8a02] ⊢ |

## Lo que sigue

El volumen 8 deja el redondeo y mira los pesos mismos: cuánto peso pierde la clave correcta al subir
la temperatura, qué cuesta eso cuando cada celda sortea su valor, a lo largo de un recorrido entero,
y dónde pierde ese peso una red entrenada para jugar a la Vida.

<!-- Referencias al paper: las genera analysis/doc_refs.py desde manuscript/result-ids.json; no editar a mano. -->
[4cc3f233]: paper.md#l3-el-grado-2-se-anula-en-el-límite-de-autómata-celular "ref:4cc3f233-fedc-4cde-8247-31c484c1f32f"
[63d1f692]: paper.md#l4-robustez-incondicional-para-reglas-lineales "ref:63d1f692-786f-4cd6-8873-cb2f79a4a405"
[681b8a02]: paper.md#l4-robustez-incondicional-para-reglas-lineales "ref:681b8a02-2594-4f0e-8d5b-c8ba59ca020c"
