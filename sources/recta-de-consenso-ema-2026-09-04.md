# La recta de consenso: por qué ningún ponderado cierra el caso EMA

Fecha: 2026-09-04. Estado: `coq/theories/ConsensusLineEMA.v`, 11 resultados,
0 `Admitted`, `check.sh` código 0.

## La pregunta que cierra, y en qué dirección

[`small-gain-ponderado-obstruccion-ema-2026-09-04.md`](small-gain-ponderado-obstruccion-ema-2026-09-04.md)
dejó un objetivo preciso: exhibir pesos con $\rho(G)<1$ para la matriz de $4\times4$, o
probar que no existen. **No existen**, y la razón no es de tamaño ni de parámetros.

## La imposibilidad

`no_weighting_if_all_rows_ge_one`: si toda fila de una matriz no negativa suma $\ge1$,
entonces no hay pesos positivos $d$ ni $q<1$ con $\sum_jG_{ij}d_j\le q\,d_i$ para todo $i$.

Es Perron–Frobenius —$\rho(G)\ge\min_i\sum_jG_{ij}$— pero hecho a mano y **sin teoría
espectral**, que es lo que lo vuelve mecanizable en este bundle. El truco es evaluar la
condición en el índice $i_0$ donde el peso es **mínimo**: ahí $d_j\ge d_{i_0}$ para todo
$j$, luego
$$\sum_j G_{i_0j}d_j \;\ge\; \Big(\sum_j G_{i_0j}\Big)d_{i_0} \;\ge\; d_{i_0},$$
mientras que la condición exigía $\le q\,d_{i_0} < d_{i_0}$. Contradicción.

Como las filas del mapa de cuatro componentes ya estaban probadas $\ge1$ el día anterior, la
hipótesis se cumple y la ruta ponderada queda cerrada.

## La razón de fondo, que es lo que importa

El bloque de auto-destilación $(p,p')$ es
$$\begin{pmatrix}1-\lambda' & \lambda'\\ \beta & 1-\beta\end{pmatrix},$$
una matriz **estocástica**: cada fila es una mezcla convexa. Toda matriz estocástica tiene
autovalor $1$ con autovector constante $(1,1)$. La dirección de **consenso** $p=p'$ es
neutra.

Consecuencia, y es fuerte: sin término de conducta, **todo** punto de la diagonal es fijo
(`ema_diagonal_is_fixed`) y no hay otros (`ema_fixed_implies_diagonal`). El conjunto de
equilibrios de la auto-destilación libre es una **recta**, no un punto. Luego
`ema_free_uniqueness_fails`: la pieza 1 de la estabilidad rápida —unicidad del equilibrio— falla de entrada.

Eso reencuadra el problema. No es que el método de small-gain sea débil: **ninguna norma
puede dar contracción donde hay un continuo de puntos fijos**. Buscar mejores pesos era
buscar en el lugar equivocado.

## Y lo que sí cierra el caso

`consensus_cut_by_behaviour`: con el término $\eta b$ en la fila de $p$, un punto de la
diagonal es fijo **si y sólo si** $b$ se anula ahí. La conducta **recorta** la recta de
consenso al conjunto de sus ceros.

Entonces la unicidad del equilibrio bajo auto-destilación no se decide con argumentos de
contracción, sino contando **ceros de $b$**.

Y ahí aparece la conexión que vale la pena registrar: la cadena de la capa tanh probó
—`FixedPointUniquenessOrbit.v`, por otra vía y para otra cosa— que sobre la familia de
claves-cubo la conducta tiene un **único** cero. Es decir, el resultado que rescata la
unicidad de la estabilidad rápida bajo auto-destilación ya estaba probada, en el otro extremo de esta línea
de trabajo, antes de que se supiera para qué servía.

## Alcance honesto

- La imposibilidad es del **certificado** de small-gain ponderado. Y, por la recta de
  consenso, también de la unicidad para el mapa **libre** (sin conducta) — ahí no es
  ausencia de certificado sino falsedad del enunciado.
- Con conducta, lo probado es la equivalencia «fijo en la diagonal $\iff b=0$», **no** la
  unicidad del mapa completo: falta descartar puntos fijos **fuera** de la diagonal cuando
  $b\ne0$, que con conducta ya no se sigue de `ema_fixed_implies_diagonal`. Ése es el
  siguiente hueco acotado, y es pequeño.
- Escalar, un grado de libertad por jugador. La forma EMA estándar se declara; §2.2 nombra
  el *teacher* pero no escribe su actualización.

## Método: lo que esta línea viene enseñando

Cuatro veces en tres días el error tuvo la misma forma —razonar sobre la **etiqueta o la
forma** de un objeto en vez de sobre el objeto—: una categoría afirmada sin releer el aviso
que nombraba la técnica; una cota que decae sin preguntar de qué era cota; un
«$2\times2\to4\times4$» que contaba el tamaño en vez de mirar que las filas nuevas eran
estocásticas; y la búsqueda de pesos mejores cuando el obstáculo era un continuo de
equilibrios.

En los cuatro casos, el paso que destrabó fue el mismo: **instanciar el objeto y mirarlo**.
