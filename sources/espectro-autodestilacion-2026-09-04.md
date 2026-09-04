# El espectro de la auto-destilación: $\lambda'$ sí es un hecho espectral

Fecha: 2026-09-04. Estado: `coq/theories/SelfDistillationSpectrum.v`, 11 resultados,
0 `Admitted`, `check.sh` código 0. Entra al paper como **Observación 5ter** (Apéndice K.4).

## La no-conexión que retira

La tabla de símbolos del paper declaraba, para $\lambda'/\mu'$:

> «$\lambda'$ **no** es un hecho espectral (§4.1): comparte la intuición de rigidez con el
> $\lambda$ de la Definición 5, ninguna identidad entre ambos se prueba aquí».

La segunda mitad sigue en pie. La primera era falsa, y estaba a una línea de álgebra de
verse — la línea que ya estaba escrita, sin que nadie la mirara, dentro de la recta de
consenso probada horas antes.

## La descomposición

Con la tasa estándar de la media móvil, $p'_{t+1}=(1-\beta)p'_t+\beta p_t$, el bloque de
auto-destilación se diagonaliza exactamente y a mano:

**La diferencia.** Para $d_t:=p_t-p'_t$,
$$d_{t+1}=(1-\lambda')p+\lambda'p'-(1-\beta)p'-\beta p=\bigl(1-(\lambda'+\beta)\bigr)d_t,$$
de donde $d_n=\bigl(1-(\lambda'+\beta)\bigr)^n d_0$ en forma cerrada.

**El consenso.** La combinación $\beta p_t+\lambda' p_t'$ se **conserva** paso a paso. Es el
autovector *izquierdo* de autovalor $1$, y es la razón de fondo de la recta de consenso de
[`recta-de-consenso-ema-2026-09-04.md`](recta-de-consenso-ema-2026-09-04.md): no es que
falte contracción, es que hay una cantidad conservada.

**El espectro.** El polinomio característico factoriza —una identidad de anillo, que `ring`
cierra en un paso—:
$$z^2-(2-\lambda'-\beta)z+(1-\lambda'-\beta)=(z-1)\bigl(z-(1-(\lambda'+\beta))\bigr),$$
de modo que el espectro es exactamente $\{\,1,\ 1-(\lambda'+\beta)\,\}$.

## Por qué importa, y no es una curiosidad de álgebra

`NUCLEO.md` define el núcleo del paper como *«libertad dinámica = $1-\gamma$, que se
generaliza al **espectro del mapa acoplado**»*. El segundo autovalor tiene **literalmente**
esa forma, con $\lambda'+\beta$ en el papel de $\gamma$. En el eje de auto-destilación, el
margen de libertad dinámica es $1-(\lambda'+\beta)$.

Y en la dirección de consenso ese margen es **exactamente cero** — que es la fila
$\gamma=1$, «filo, sin punto fijo único», del Corolario 1. El paper ya tenía nombre para el
estado en que su propio mecanismo vive de manera permanente, y en ninguna parte los
conectaba. Leído en los términos del marco: **un jugador perfectamente alineado con su
propio *teacher* no tiene margen de libertad**; la rigidez de la identidad, llevada al
límite, no es defensa sino ausencia de grados de libertad.

## La tricotomía, y una predicción que ya estaba en el paper

$$0<\lambda'+\beta<2\ \text{contrae hacia el consenso};\quad
\lambda'+\beta=2\ \text{da autovalor }-1\ (\text{período }2);\quad
\lambda'+\beta>2\ \text{separa}.$$

§2.2 declara que el barrido del Apéndice J recorre $\lambda'$ **hasta 2.0** y $\mu'$ hasta
1.8 *«para cruzar la frontera $|\lambda|=1$»*. Esta tricotomía dice **cuál** frontera es: la
del eje de auto-destilación, en $\lambda'+\beta=2$. El barrido estaba bien diseñado por una
razón que el paper no había escrito.

## Alcance honesto

- Es el bloque **libre**: sin término de conducta y sin acoplamiento al otro jugador. Con
  conducta, la recta de consenso se recorta a los ceros de $b$ y el espectro de arriba deja
  de ser el del mapa completo.
- $\beta$ es la tasa de la EMA estándar, **declarada** aquí: §2.2 nombra el *teacher* pero
  no escribe su actualización.
- Escalar, un grado de libertad por jugador.
- **No** se prueba identidad alguna entre $\lambda'$ y el $\lambda$ de la Definición 5. Lo
  probado es que $\lambda'$ determina un espectro **propio**; que ese espectro coincida con
  el del Jacobiano de §4 es otra afirmación, y sigue sin probarse. La nota de la tabla de
  símbolos se reescribió para decir exactamente eso, no más.

## Método

Este resultado estaba disponible desde el archivo anterior y no se vio. Lo que lo destapó no
fue más Coq sino una pregunta de calibración —«¿estás derivando?»— que obligó a leer qué
dice el paper **sobre** los objetos con los que se venía trabajando, en vez de seguir
trabajándolos. Las dos cosas que aparecieron —la fila $\gamma=1$ del Corolario 1 y la
no-conexión declarada en la tabla de símbolos— llevaban meses escritas.

Vale como regla: cuando una línea de trabajo produce varios resultados seguidos, conviene
gastar un paso en releer qué afirma el paper sobre esos mismos objetos. El costo es bajo y
acá devolvió el resultado más central de la serie.
