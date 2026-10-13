src: revisión conceptual del 2026-09-26, cruzando dos resultados que el paper ya tiene y
  nunca conecta: la optimalidad KL del filtro rápido (§4, `GibbsVariationalKL.v`) y el
  congelamiento del juego lento sobre el mapa acoplado (`SlowRuleGameFrozenAtFastEquilibrium.v`).
title: El marco entero son la primera y la segunda derivada de UNA sola función de partición
  — y por eso el juego lento se congela exactamente cuando la conducta se anula
o/: Claude Code (sesión 2026-09-25/26)
coq: `CubeExpectationIsLinear.v` (la linealidad de la esperanza de cubo, ⊢) y
  `ZZZExpFam.v` → `ExponentialFamilyGradient.v` (la identidad ∂ log Z = primer momento).
  Derivación a mano verificada numéricamente antes de mecanizar: identidad a
  $8{,}7\cdot10^{-11}$ sobre $g_j$ arbitrarias, y a $3{,}0\cdot10^{-9}$ en la instancia
  matricial $\nabla_{W_q}\log Z=(1/T)(W_k\langle e\rangle_w)p^\top$.

# La identidad de familia exponencial, y qué explica

## 1. El hallazgo: tres piezas que el paper tiene y no ensambla

El paper contiene, todas en §4 y en K.13, las tres piezas de una sola estructura:

1. **§4 (L1922)** — el filtro rápido es **KL-óptimo**: $b$ «no es sólo una normalización
   elegida a mano, sino la solución de $\mathcal F[q]-\mathcal F[w]=T\cdot\mathrm{KL}(q\Vert w)\ge0$,
   con igualdad syss $q=w$» (Gibbs / Donsker–Varadhan; `GibbsVariationalKL.v`, ⊢ para $R=2$).
2. **§4 (L1937)** — el objeto es una **familia exponencial con parámetro natural $\alpha/T$**.
   Aparece **una sola vez** en las 6.500 líneas.
3. **§4 (L1926)** — la respuesta es un **segundo** momento:
   $\partial b/\partial N=(1/T)\mathrm{Cov}_w(V,C)$ (fluctuación-disipación).

Y K.13 (L4914–4928) enuncia el reparto por orden de momento —primer momento para el
equilibrio y el campo lento, segundo para la estabilidad— pero **acotado a claves de cubo** y
vía el operador de ruido.

**Nunca se dice lo que las une**: que el marco entero son la primera y la segunda derivada de
**una misma** $\log Z$.

## 2. La identidad, a mano

Con $Z(s)=\sum_j e^{g_j(s)}$ y $w_j=e^{g_j}/Z$:

$$(\log Z)'=\frac{Z'}{Z}=\frac{\sum_j e^{g_j}g_j'}{Z}=\sum_j w_j\,g_j'.$$

Es la regla de la cadena más $Z>0$. El campo lento **es** una esperanza bajo la propia medida
de Gibbs: la identidad estándar $\nabla\log Z=\mathbb E[\text{estadístico suficiente}]$.

Instanciada en la parametrización del paper ($g_j=\alpha_j/T$, $\alpha_j=(W_qp)^\top(W_ke_j)$):

$$\nabla_{W_q}\log Z=\tfrac1T\,(W_k\langle e\rangle_w)\,p^\top,$$

que es **exactamente** la fórmula que `SlowRuleGameFrozenAtFastEquilibrium.v` **postula** como
`Definition freegradWq`. O sea: la fórmula era correcta y la derivación faltaba.

## 3. Por qué esto explica el congelamiento

La conducta es $b=W_v\langle e\rangle_w$: **también** un primer momento, del **mismo**
estadístico. El punto fijo residual fuerza $b=0$, luego $\langle e\rangle_w=0$ con $W_v$
inyectiva, luego el campo lento se anula — porque está construido con el mismo promedio.

No es una casualidad de la parametrización de la atención. Es la estructura de una familia
exponencial cuyo objetivo lento es la **misma** $\log Z$ que su capa rápida optimiza. Medido:

| objeto | en el equilibrio |
|---|---|
| $\lVert\langle e\rangle_w\rVert$ (primer momento, compartido) | $2{,}8\cdot10^{-17}$ |
| $\lVert\nabla_{W_q}\log Z\rVert$ (campo lento) | $8{,}9\cdot10^{-17}$ |
| $\lVert\mathrm{Cov}_w(V,C)\rVert$ (segundo momento) | $1{,}147$ |

La curvatura no se entera, y por eso la **estabilidad** sobrevive: es la segunda derivada.

## 4. Qué habilita

**(a) El resultado se generaliza más allá de la atención.** Enunciado bien: *en todo sistema
de dos escalas donde la capa rápida se sienta en el óptimo de Gibbs de una energía libre y la
capa lenta descienda esa misma energía libre, el campo lento se anula en todo equilibrio
rápido donde el estadístico suficiente compartido se anule.* Es un teorema sobre sistemas de
dos escalas de Gibbs, no sobre *softmax*.

**(b) El arreglo pasa a ser principiado, y predice cuál funciona.** La nota de la Observación 5
—«mover $W_v$ exige otro objetivo, p. ej. un error de predicción completo»— deja de ser una
salvedad: el objetivo lento **tiene que** o no ser la misma $\log Z$, o acoplarse al **segundo**
momento. Y `MomentOrderDecidesTheSlowField.v` ya demuestra que los acoplamientos de primer
momento son **exactamente** los que mueren, así que un objetivo lento acoplado a la covarianza
sobrevive. Principio de diseño con demostración debajo.

**(c) Reformula el problema abierto que motivó el marco.** «La estabilidad rápida para el campo
*softmax* libre» es vago. En este lenguaje: el equilibrio es una condición de **primer** momento
y la estabilidad una de **segundo**. El problema abierto es entonces: **¿se puede controlar el
segundo momento sobre la variedad donde el primero se anula?** Eso dice qué demostrar.

**(d) Desarma la concesión de §1.1.** §1.1 dice que «nada en Lewin fuerza el *softmax* sobre un
máximo, una media o una lectura lineal», mientras §4 demuestra que sí: es el único minimizador
de la energía libre —el máximo es $T\to0$, la uniforme $T\to\infty$—. La elección de modelado no
es «por qué *softmax*» sino «por qué energía libre», que es un compromiso variacional con
nombre. §1.1 regala el mejor activo estructural del paper.

## 5. Alcance, sin inflar

- La identidad mecanizada es la de **una dirección escalar** ($s\mapsto\log Z$). La versión
  matricial se obtiene instanciando dirección por dirección; **no** se mecaniza el gradiente
  matricial completo.
- **No** re-demuestra la optimalidad de Gibbs (eso es `GibbsVariationalKL.v`, ⊢ para $R=2$) ni
  la forma cerrada de la Observación 16.
- El corolario que conecta con el congelamiento supone que **todas** las derivadas parciales
  del logit se anulan; en el archivo del juego lento congelado eso viene de
  $\langle e\rangle_w=0$, que es un paso ya demostrado ahí. La sustitución de la
  `Definition freegradWq` por la identidad derivada queda **pendiente** y es el siguiente paso
  concreto.
- Se enuncia con las energías ya divididas por $T$: la identidad no necesita $T$, y meterlo
  obliga a pelear con el wrapper `mult_real_fct` de `derivable_pt_lim_scal` sin ganar contenido.

## 6. Nota de proceso

Seguir el paso 1a del skill —*leer el archivo entero y los vecinos antes de escribir un lema en
su área*— cambió **tres** decisiones, y hay que registrarlo porque el ahorro fue real:

1. `derivable_pt_lim_sum_f_R0` (`LyapunovQuadraticDerivative.v:82`) **ya es** el lema de
   derivada de suma finita que estaba re-derivando, con la misma prueba por conversión.
2. Pero **no** se importa, porque ese módulo exporta `V`, que está en
   `known-stdlib-collisions.txt` **y** en `known-duplicate-names.txt`: traer un nombre de una
   letra en colisión conocida por una pieza de plomería es el riesgo del incidente `disc`. Se
   re-deriva local, con nombre propio y la nota adentro.
3. `sum_f_R0_pos` genérico existe en **cinco** módulos. La sexta copia habría sido «duplicar por
   accidente». Y para una suma de `exp` la positividad es **incondicional**, así que la versión
   especializada (`expfam_Z_pos`) es **más simple** que la genérica: no necesita hipótesis.

También quedó nombrado un lema que sí conviene conocer:
`derivable_pt_lim_pointwise_eq` (`FluctuationDissipationGeneralDirection.v:102`) es la
congruencia puntual de `derivable_pt_lim`, que no está en la stdlib y este proyecto ya tiene.
