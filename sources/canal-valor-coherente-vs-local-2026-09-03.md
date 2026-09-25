# El canal de valor, calculado: coherente vs localizado

Fecha: 2026-09-03. Estado: `coq/theories/ValueChannelCoherentLocal.v`, 12 resultados,
0 `Admitted`, `check.sh` código 0.

## El hueco que cierra

[`criterio-canal-de-valor-2026-09-03.md`](criterio-canal-de-valor-2026-09-03.md) dejó el
criterio en función de $c_V$, y a $c_V$ como **parámetro con lectura, no cantidad
derivada**, porque la identidad de fluctuación-disipación mecanizada es la propia ($D_pb$)
y no la cruzada ($D_Eb^P$). Derivarla parecía exigir el proyecto pendiente de diferenciar
la *softmax*.

No lo exigía, y la razón es la de siempre en este proyecto: mirar **dónde** se decide la
pregunta antes de traer maquinaria. El criterio se decide en el régimen de pesos uniformes
—es donde `smallgain_at_high_T` opera y donde el canal de enrutamiento ya se apagó—. Y ahí
la conducta es
$$b \;=\; \frac{W_v}{R}\sum_{i=1}^{R} e_i,$$
**lineal** en el estado del entorno. Derivarla es aritmética. La *softmax* no aparece.

## El hallazgo: el $1/R$ no siempre descuenta

La Observación 5bis dice que a pesos uniformes el canal de valor se preserva «reescalado
por $1/R$». Calculado exactamente, ese reescalado **depende de cómo cambia el entorno**, y
esa distinción no estaba enunciada en ningún lado:

**Perturbación localizada** — cambia una sola región $j$:
$$\Delta b \;=\; \frac{W_v}{R}\,d.$$
Aquí sí aparece el $1/R$. El entorno granular protege.

**Perturbación coherente** — todas las regiones se desplazan a la vez, $e_i\mapsto e_i+d$:
$$\Delta b \;=\; W_v\,d \quad\text{(exacto)}.$$
**No hay descuento.** El $1/R$ del promedio se cancela contra las $R$ regiones que se
movieron. Da igual cuántas regiones haya.

Ambas son igualdades, no cotas. Y como $|W_v|$ se **alcanza**
(`value_channel_constant_is_tight`), la constante del criterio es óptima: no es una cota
floja que un argumento más fino pueda mejorar. El criterio queda, ya sin parámetros
postulados,
$$|1-\lambda'| \;+\; \eta\,|W_v| \;<\; 1.$$

## Lectura

**La granularidad del entorno amortigua el cambio puntual, no el sistémico.** Repartir el
entorno en muchas regiones protege a la persona de que una región cualquiera se mueva —eso
entra dividido por $R$—, pero no la protege en absoluto de que el entorno se desplace
entero: un cambio coherente atraviesa el canal de valor a fuerza completa, con cualquier
número de regiones y a cualquier temperatura.

Es una consecuencia que el marco venía insinuando sin decir: la persona puede volver difusa
su atención y puede tener un entorno muy segmentado, y aun así queda expuesta a lo que le
pase al entorno *en bloque*. Lo que amortigua no es la granularidad sino el peso del canal
de valor.

## Alcance honesto

- **Pesos uniformes exactos**, que es el límite idealizado de la Observación 5bis
  ($T\to\infty$ o $W_k\to0$), no una afirmación sobre $T$ grande finita. Para $T$ finita
  hay que sumar el término de enrutamiento $K/T^2$, que el criterio ya lleva.
- **Escalar**: $W_v$ y las regiones escalares. El caso matricial cambia $|W_v|$ por la
  norma de operador y no toca el argumento.
- Es una **sensibilidad calculada en un régimen**, no la identidad de fluctuación-disipación
  cruzada en general: fuera del régimen uniforme, $D_Eb$ sigue sin mecanizar. Ése continúa
  siendo el hueco acotado de esta línea.

## Qué queda

La cadena de hoy —capa tanh, small-gain, criterio del canal de valor, y este cálculo— dejó
la línea del mapa acoplado en un estado donde lo que falta está nombrado y es finito:

1. $D_Eb$ fuera del régimen de pesos uniformes. Categoría (a), y ahora sí necesita
   diferenciar la *softmax* de verdad.
2. Descongelar las copias EMA. **Refutado el 2026-09-04**: era cierto que el núcleo
   abstracto no se reescribe, y falso que por eso el caso se cerrara igual. La
   actualización EMA es una combinación convexa, su fila de ganancias suma exactamente 1,
   y la del jugador queda $\ge1$ en cuanto $p'$ deja de ser constante — sin ponderar el
   argumento de norma del máximo es **imposible**, no difícil. Ver
   [`small-gain-ponderado-obstruccion-ema-2026-09-04.md`](small-gain-ponderado-obstruccion-ema-2026-09-04.md).
   Sigue siendo categoría (a), pero por la ruta ponderada y con $\rho(G)<1$ por delante.
3. La pieza 2 de la estabilidad rápida, estabilidad asintótica global de la EDO, que no se sigue de la
   contracción del mapa. Categoría (a) con técnica estándar (función de Lyapunov), pero no
   intentada.
4. El caso vectorial por norma inducida. Categoría (a), mecánico.
