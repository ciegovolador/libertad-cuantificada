# El criterio del canal de valor

Fecha: 2026-09-03. Estado: `coq/theories/ValueChannelCriterion.v`, 7 resultados,
0 `Admitted`, `check.sh` código 0.

## De dónde salió

`CoupledSmallGain.v` dejó una pregunta con nombre y forma: la condición *small-gain*
define un abierto de parámetros, pero **¿es no vacío para la instancia de atención?** Se
registró como categoría (a) — acotada, con técnica identificada.

El hallazgo que la desbloqueó vino de auditar un error propio. En la sesión anterior había
afirmado que el mapa acoplado era categoría (b), «sin técnica evidente», *sin releer el
aviso que nombra la técnica*. Al buscar sistemáticamente otras instancias del mismo patrón
—un ítem declarado abierto que en realidad nombra su propia ruta de ataque— apareció
`estado-nucleo-...-2026-08-31.md` §3.a.6, «diferenciar la *softmax* … es un proyecto de
diferenciabilidad aparte, **sin mecanizar**», citado en varias filas como «el mismo hueco
de siempre».

Eso está **stale** para el uso que hacía falta. `AttentionNonExpansivePaperThreshold.v`
contiene, sin condiciones,
$$\Big\|\tfrac1T\,\mathrm{Cov}_w(V,C)\,W_q\Big\|_{op} \le \tfrac{1}{T^2}\,b_vR_E^2\cdot b_kR_E^2\cdot b_q,$$
y por la identidad de fluctuación-disipación $D_pb=\tfrac1T\mathrm{Cov}_w(V,C)W_q$ eso **es**
una cota de Jacobiano de la softmax, mecanizada. No es el cálculo simbólico general de
derivadas de softmax —que en efecto sigue sin hacerse—, pero es exactamente la cota que la
pregunta de no vacuidad necesitaba. La lección se repite: un «sin mecanizar» de hace un mes
puede ser cierto en general y falso para el uso concreto.

## El error que casi cometo

La cota decae como $1/T^2$. La conclusión inmediata —«subiendo $T$ las sensibilidades se
van a cero, luego la región small-gain es no vacía»— es **falsa**, y el propio paper la
refuta en la Observación 5bis: el acoplamiento viaja por dos canales estructuralmente
independientes, el **enrutamiento** (los pesos $w_i$, vía $W_q,W_k,T$) y el **paso de
valor** ($V_i=W_ve_i$, vía $W_v$); con pesos uniformes ($T\to\infty$) *«el canal de valor
se preserva exactamente, sólo reescalado por $1/R$: el canal de enrutamiento se apaga sin
apagar el de valor»*.

Vale la pena registrar la forma del error, porque es la misma de siempre: tomar una cota
que decae, no preguntarse **de qué** es cota, y extrapolar a una cantidad que incluye un
término que la cota no cubre.

## El resultado

Separando ambos canales, $\|D_Eb^P\| \le K/T^2 + c_V$, con $K$ del enrutamiento y $c_V$ del
valor. La temperatura sólo apaga el primer sumando, así que la condición small-gain

$$|1-\lambda'| + \eta\big(K/T^2 + c_V\big) < 1$$

tiende, cuando $T$ crece, a $|1-\lambda'| + \eta\,c_V < 1$. Y ése es exactamente el umbral:

> **La región *small-gain* es no vacía si y sólo si $|1-\lambda'| + \eta\,c_V < 1$.**

Suficiente a temperatura bastante alta (`smallgain_at_high_T`, con $T_0$ explícito y sin
raíces: basta $T>1+\eta K/\varepsilon$ con $\varepsilon$ el margen del criterio) y
**necesario** a toda temperatura (`sg_limit_is_value_criterion`, porque el término de
enrutamiento sólo suma ganancia). `temperature_cannot_rescue` lo dice en negativo, y
`value_channel_iff_smallgain_reachable` empaqueta la equivalencia.

## Lectura

**Dos jugadores no se desacoplan subiendo la temperatura.** Por difusa que se vuelva la
atención de cada uno, el paso de valor los mantiene acoplados. Para estabilizar el juego
hay que debilitar $W_v$, achicar el paso $\eta$, o repartir sobre más regiones $R$.

Es la Observación 5bis —«ninguno de los dos canales puede sustituir al otro»— pasando de
enunciado estructural a **consecuencia dinámica**: el canal que no se puede apagar por
temperatura es el que decide si el juego acoplado tiene equilibrio único.

## Alcance honesto

- $c_V$ es **parámetro con lectura, no cantidad derivada**. Lo mecanizado es la identidad
  de fluctuación-disipación en la dirección **propia** ($D_pb$); la **cruzada** ($D_Eb^P$)
  no lo está. Ése es el siguiente hueco acotado de esta línea, y el que convertiría el
  criterio en una desigualdad sobre $W_v, R, \eta$ explícitos.
- Hereda todo el alcance de `CoupledSmallGain.v`: teachers EMA congelados, caso escalar,
  sin la pieza de estabilidad asintótica global.
- **No se afirma nada sobre el caso en que el criterio falla.** Que el certificado
  small-gain no exista no prueba que el mapa no contraiga: es ausencia de certificado, no
  presencia de inestabilidad.

## Una conexión que queda anotada, no reclamada

La Proposición 1 identifica el autómata celular clásico con el límite $T\to0^+$. En ese
polo el término de enrutamiento $K/T^2$ **diverge**, de modo que el certificado small-gain
es exactamente lo que se pierde al acercarse al régimen de autómata. Es sugerente —diría
que la complejidad de los autómatas vive donde este certificado no llega— pero es
estrictamente una observación sobre la **cota**, no sobre el sistema: una cota que estalla
no prueba inestabilidad. Anotado como pregunta, no como resultado.
