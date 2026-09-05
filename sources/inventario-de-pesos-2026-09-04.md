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

**NO componen** (familias distintas), y así está declarado en los archivos:
- **suma cero posicional** (atención, normalizada) con **saturación $\tanh$** (transporte, sin
  normalizar). Cada uno vale en su descomposición; la composición **no está establecida**.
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
