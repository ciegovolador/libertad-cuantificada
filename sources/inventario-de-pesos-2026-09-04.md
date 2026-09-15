# Inventario de «pesos»: qué compone con qué

Fecha: 2026-09-04. Estado: guardia mecánica en `tests/test_weight_family_mixing.py`
(127 tests, incluye auto-test del detector); barrido del corpus: **0 violaciones**.

## Por qué existe este documento

Este proyecto arrastra **varias familias de coeficientes que juegan el mismo papel narrativo**
—«los pesos», «los términos cruzados», «los dos parámetros»— y son **objetos formalmente
distintos**. Componer resultados entre familias es inválido.

En la sesión del 2026-09-04 ese error se cometió **tres veces**, siempre **en prosa**:

1. parámetros del modelo LQ ($a_0,c_0$) leídos como entradas del Jacobiano ($b,c$);
2. las $n{=}2$ **coordenadas** de claves-cubo leídas como las $R$ **regiones** del entorno;
3. coeficientes de **transporte** ($m_i/s$) leídos como pesos de **atención** ($w_i$).

**Ninguna llegó a un teorema.** La disciplina de tipos de Coq las mantuvo separadas sin que
nadie se lo pidiera. Este documento y la guardia convierten esa protección accidental en
explícita.

## Las familias

| familia | símbolo | ¿normalizada? | dónde se define | qué depende de ella |
|---|---|---|---|---|
| **atención** | $w_i$ | **Sí**, $\sum_i w_i=1$ (softmax) | `AttentionWeightedContainment.v` (`bw`) | factor de contención $1/w_j$; **suma cero posicional** (la normalización *es* el argumento); número efectivo $1/\sum w_i^2$ |
| **región** (caso especial de atención) | $1/R$, `Rreg` | Sí, uniforme | `ValueChannelCoherentLocal.v` (`bunif`) | el factor $R$; coherente-vs-local; la dependencia de norma |
| **transporte** | $m_i/s$ | **No** | `ProductMeasureCubeKeysN2.v`, `SeparabilityFromCubeKeys.v` (`b_gen`), `CoupledSmallGain.v` (`bsep`) | separabilidad derivada; el acoplamiento **es** la off-diagonal; saturación $\tanh$ |
| **parámetros LQ** | $a_0,c_0$ | — | `RedQueenIndependence.v` | RR1/RR2; **no** son entradas de Jacobiano |

## Qué compone y qué no

**Sí componen** (misma familia):
- $1/w_j$ con la suma cero: los dos usan los pesos de **atención**. La normalización $\sum w=1$
  es lo que hace válido el argumento.
- El factor $R$ con $1/w_j$: **región** es **atención** en el caso uniforme $w_i=1/R$.

**AHORA SÍ COMPONEN, pero sólo en claves-cubo** (`ProductMeasureBridgesWeights.v`, añadido el
mismo día). Las dos familias indexan cosas distintas y **el cubo las relaciona**: las
**regiones** son los $2^n$ **vértices**, las **coordenadas** son $n$, y el **producto de
medida** es el puente. Los pesos de vértice **suman 1** (o sea *son* la familia de atención, y
los argumentos de suma cero les aplican) y **factorizan** en marginales por coordenada. De ahí
`containment_compounds_over_coordinates`: el factor de contención de un vértice es el
**producto** de los factores por coordenada — **la contención compone multiplicativamente**, y
crece exponencialmente en $n$.

Y `marg_m_is_saturation_gap`: $\mathrm{marg}_m(a)=(1-\tanh a)/2$ **exacto** — la marginal **es**
la distancia a la saturación. **Con el aviso**: `saturation_bounds_sensitivity` es una
**desigualdad**, así que lo que coincide con el peso posicional es la **cota** de la
sensibilidad, no la sensibilidad. En claves-cubo la posición **fija el techo** de la
sensibilidad: los ejes quedan **atados**, no identificados.

**NO componen** (familias distintas) fuera de esa instancia, y así está declarado:
- suma cero posicional con saturación $\tanh$ **en general** — el puente es específico de
  claves-cubo y de $n=2$ mecanizado.
- el reparto $1/R$ (sobre $R$ **regiones**) con la separabilidad derivada (sobre $n{=}2$
  **coordenadas** de claves-cubo). Son dos instancias del mismo modelo, no una composición.
- cualquier lectura de RR1/RR2 en términos de $b,c$ del Jacobiano.

## El puente prosa↔teorema en `ContainmentAsymmetry.v`

Ese archivo es el único que **usa las dos familias**: sus filas small-gain toman constantes de
`bsep` (**transporte**) mientras que el reparto $1/R$ se justifica con
`value_gain_coherent`/`value_gain_local` (**región**). Barrido el 2026-09-04: **ningún
enunciado mezcla las dos**; el puente vive sólo en la prosa de la cabecera, y ahí está
declarado como tal. Es la situación honesta, no un descuido — pero es exactamente el lugar
donde una cuarta metida de pata entraría.

## La guardia

`tests/test_weight_family_mixing.py` falla si el **enunciado** de un `Theorem`/`Lemma`/
`Corollary` menciona marcadores de **atención/región** y de **transporte** a la vez. Si alguna
composición fuera genuinamente intencional, se agrega el nombre a `ALLOWED` **con
justificación escrita** — que es justamente la discusión que hay que forzar.

Regla de oro: **antes de componer dos resultados, comprobar que sus pesos son la misma familia;
si no lo son, decirlo y no componer.**
