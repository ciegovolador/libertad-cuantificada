# Small-gain ponderado, y por qué los teachers EMA no entran sin pesos

Fecha: 2026-09-04. Estado: `coq/theories/WeightedSmallGainEMA.v`, 14 resultados,
0 `Admitted`, `check.sh` código 0.

## Qué se venía afirmando, y por qué era falso

`CoupledSmallGain.v` cerró el par $(p,E)$ con los teachers **congelados** —dos de las
cuatro componentes de $x=(p,p',E,E')$—. En los registros de ayer quedó anotado, tres veces,
que descongelarlos era categoría (a) porque *«la matriz de ganancias pasa de $2\times2$ a
$4\times4$ y el núcleo abstracto no se reescribe»*.

Las dos mitades de esa frase son ciertas. La conclusión que se les colgaba —que por eso el
caso EMA se cierra igual— **no lo es**, y el propio intento de instanciar la matriz lo
muestra en el primer renglón.

## La obstrucción

La actualización EMA estándar, $p'_{t+1}=(1-\beta)p'_t+\beta p_t$, es una **combinación
convexa**. Sus ganancias son $|\beta|$ y $|1-\beta|$, que para $\beta\in[0,1]$ suman
**exactamente 1**. Una fila que suma 1 no contrae en norma del máximo lisa: es no
expansiva, y nada más.

Y hay algo peor, que es lo que realmente rompe el argumento. Con el teacher congelado, el
término $\lambda'\bar p$ era una **constante** y aportaba $0$ a la fila del jugador. Al
descongelarlo, $p'$ es una variable y aporta $|\lambda'|$. Entonces la fila de la persona
vale
$$\underbrace{|1-\lambda'|+|\lambda'|}_{=\,1}\;+\;\eta(L_{pp}+L_{pe})\;\ge\;1,$$
porque el término de conducta **se suma encima** en vez de competir contra el resto. Es
$\ge1$ para cualquier elección de parámetros admisibles.

O sea: descongelar los teachers no vuelve *difícil* el argumento de norma del máximo, lo
vuelve **imposible**. No es cuestión de ajustar $\eta$ ni $T$ ni $W_v$.

Vale la pena registrar la forma del error, porque es la tercera vez en dos días que aparece
la misma: **contar el tamaño del objeto en vez de mirar su estructura**. «Pasa de $2\times2$
a $4\times4$» describe la forma; lo que decidía era que las filas nuevas son estocásticas.

## El rescate, y su precio

La salida estándar es **ponderar**: contraer en $\max_i|x_i|/d_i$ con pesos $d_i>0$.
`weighted_small_gain` da el teorema general en dimensión $n$:

> si $\sum_j G_{ij}\,d_j \le q\,d_i$ para cada fila $i$, el mapa contrae con factor $q$ en
> la norma del máximo ponderada por $d$.

El caso sin pesos es $d\equiv1$, y `CoupledSmallGain.v` es el caso $n=2$ —de modo que esto
generaliza lo de ayer en vez de duplicarlo—.

Con pesos, la fila del teacher **sí** baja de 1, y hace falta exactamente $d_0<d_1$: el
teacher tiene que «medir» más que el estado que lo alimenta (`ema_row_weighted_ok`). Pero
no es gratis: `person_row_weighted_increases_in_d1` prueba que la fila del jugador **crece**
con $d_1$, porque contiene $|\lambda'|d_1$. Subir $d_1$ arregla una fila y estropea la otra.

Esa tensión es real y no se resuelve eligiendo bien: la existencia de un ponderado válido es
exactamente la condición espectral $\rho(G)<1$ sobre la matriz de ganancias, por
Perron–Frobenius. Ahí es donde queda la línea.

## Alcance honesto

- La forma EMA $p'_{t+1}=(1-\beta)p'_t+\beta p_t$ es la **estándar**, y se declara aquí:
  §2.2 nombra el *teacher* EMA pero no escribe su actualización. No se deriva del paper.
- `weighted_small_gain` es el teorema general; **no** se instancia todavía el mapa de cuatro
  componentes ni se exhibe un $d$ que funcione. Lo probado sobre las filas son las cotas que
  deciden si tal $d$ puede existir, no su existencia.
- Escalar por componente, y sin tocar la pieza 2 de la estabilidad rápida.

## Qué queda, y qué cambió de forma

1. ~~**$\rho(G)<1$ para la matriz de $4\times4$**~~ — **resuelto el mismo día, en
   negativo**: no existen tales pesos, porque toda fila suma $\ge1$ y el bloque EMA es
   estocástico (la dirección de consenso es neutra y los equilibrios libres forman una
   recta). Ninguna norma sirve. Ver
   [`recta-de-consenso-ema-2026-09-04.md`](recta-de-consenso-ema-2026-09-04.md).
2. $D_Eb$ fuera del régimen de pesos uniformes — ahora sí pide diferenciar la *softmax*.
3. La pieza 2 de la estabilidad rápida, estabilidad asintótica global de la EDO. Técnica estándar (Lyapunov),
   no intentada.
4. El caso vectorial por norma inducida. Mecánico.

Y una observación de método que este archivo deja probada más que argumentada: en esta
línea, **cada vez que un registro dijo «es lo mismo pero más grande», estaba equivocado**.
