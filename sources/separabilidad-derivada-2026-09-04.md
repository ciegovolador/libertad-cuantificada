# La separabilidad no es una elección de modelo

Fecha: 2026-09-04. Estado: `coq/theories/SeparabilityFromCubeKeys.v`, 6 resultados,
0 `Admitted`, `check.sh` código 0.

## El supuesto blando que quedaba

`CoupledSmallGain.v` introduce el acoplamiento separable
$$b(p,e)=\beta_1\tanh(p/s)+\beta_2\tanh(e/s)$$
y declara, con todas las letras, que *«la separabilidad es una **elección de modelo**
declarada, no derivada de la instancia de atención»*. Todo el arco del techo
([`techo-del-acuerdo-2026-09-04.md`](techo-del-acuerdo-2026-09-04.md)) y de la contención
([`contencion-asimetria-2026-09-04.md`](contencion-asimetria-2026-09-04.md)) se apoya en esa
forma. Era el último supuesto blando del arco.

## Se deriva

[`biyecciones-vnc-qkv-2026-09-04.md`](biyecciones-vnc-qkv-2026-09-04.md) y la cadena de
claves-cubo ya tenían casi todo: sobre claves-cubo la softmax **factoriza**
(`Z2_factors`) y la media de la coordenada 1 es exactamente $\tanh$ de su propio campo
(`mean_coord1_is_tanh`). Faltaba la coordenada 2 —simétrica, `mean_coord2_is_tanh`— y
entonces, para un transporte **lineal general** (fila $(m_1,m_2)$ de $M$, **no** diagonal):

$$b_1=\tfrac1s\bigl(m_1\,\mathbb{E}[s_1]+m_2\,\mathbb{E}[s_2]\bigr)
     =\tfrac{m_1}{s}\tanh a_1+\tfrac{m_2}{s}\tanh a_2$$

que es `bsep` **exacto** (`b_gen_is_bsep`).

**La razón de fondo, en una línea**: el producto de medida da una media **por coordenada**,
así que cualquier transporte **lineal** es automáticamente una **suma** de $\tanh$. La
separabilidad no es una simplificación: es lo que la estructura de producto obliga.

## Y de paso identifica qué es el acoplamiento

El coeficiente cruzado resultó ser $m_2/s$ — el término **fuera de la diagonal** del
transporte:

- `cross_gain_is_the_offdiagonal` — la ganancia cruzada está acotada por $|m_2|/s$.
- `diagonal_transport_has_zero_cross_gain` y `diagonal_cross_constant_is_zero` — con
  $m_2=0$ la constante cruzada es **cero**, no chica: la conducta de la coordenada 1 no
  depende **en absoluto** de la 2.

> **El acoplamiento del juego de dos jugadores ES el término fuera de la diagonal del
> transporte. A transporte diagonal no hay juego.**

## La consecuencia que hay que decir en voz alta

La familia claves-cubo **con transporte diagonal** es exactamente donde viven las clausuras
de piezas de la estabilidad rápida del proyecto: `TanhBoundGlobalContraction.v`,
`FixedPointUniquenessOrbit.v`, `UniformDecreaseRate.v`, `TransportSignDichotomy.v`. Y es
exactamente el caso donde el problema **acoplado degenera** en dos problemas de un jugador.

Esos archivos **ya se declaraban de un jugador** («No es la estabilidad rápida: un jugador, entorno
congelado, una coordenada»), así que no hay ninguna sobreafirmación previa que corregir. Lo
nuevo es saber **por qué** era así, y que la frontera tiene nombre: el acoplamiento entra
con la off-diagonal, y la fuerza del acoplamiento es $|m_2|/s$.

Lectura para el arco: la región small-gain no es vacía por razones triviales. A $m_2=0$ se
cumple sola porque no hay acoplamiento; el contenido real está en $m_2\ne0$, y ahí la
condición mide exactamente cuánta off-diagonal tolera el par.

## Alcance — lo que NO se prueba

- $n=2$ coordenadas: la instancia de claves-cubo que está mecanizada.
- Transporte **lineal**. Un transporte no lineal no tiene por qué dar una suma de $\tanh$.
- La cota cruzada usa que $\tanh$ es 1-Lipschitz y **no** se prueba que se alcance (se
  alcanzaría en el límite de campo cero, donde $\tanh'=1$).
- La derivación de la forma separable es a $n=2$ **coordenadas**; el reparto $1/R$ de la
  contención es sobre $R$ **regiones** a pesos uniformes. Son dos instancias del mismo
  modelo, no una sola composición mecanizada — no confundirlas.
- Nada de esto está en `manuscript/paper.md`.
