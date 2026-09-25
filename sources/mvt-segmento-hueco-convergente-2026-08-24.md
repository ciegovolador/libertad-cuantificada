src: investigación propia (Claude Code, sesión 2026-08-24, pase de "conexiones perdidas")
title: El mismo hueco MVT/integral-de-segmento bloquea tres cierres distintos de la estabilidad rápida —
  y este proyecto ya tiene precedente de trabajo para exactamente esa técnica
o/: Claude Code

# Disparador

Tras cerrar el puente WASM/mathcomm abstracto de Apéndice K.3
(`sources/wasm-mathcomp-puente-attention-nonexpansive-km-2026-08-24.md`), el usuario pidió
un pase explícito de conexiones perdidas / 2do-3er orden (paso 1 del skill
`source-integration`). Ese pase encontró algo más grande que una conexión aislada: tres
gaps distintos, en tres archivos distintos, escritos por sesiones distintas, en momentos
distintos, todos citan **literalmente el mismo hueco matemático** con casi las mismas
palabras — y ninguno de los tres lo conecta con el hecho de que este proyecto ya tiene,
desde antes, la maquinaria Coq exacta que ese hueco necesita.

# Los tres gaps, verbatim

1. **`coq/theories/DampedWiringKMConvergence.v`** (hoy, 2026-08-24), hipótesis
   `jacobian_bound_implies_nonexpansive`: "the mean-value-theorem step -- Jacobian
   operator-norm <= 1 on K implies b itself is nonexpansive on K -- general multivariate
   calculus this project's Coq.Reals-only toolchain does not have (no mathcomp-analysis)".
2. **`coq/theories/BaillonHaddadSatiatedConvergence.v`** (2026-08-21), hipótesis
   `cocoercive_gradient`: "Baillon-Haddad's own cocoercivity content (needs integrating
   the Hessian bound along a segment -- real analysis this WASM Coq.Reals build doesn't
   have)".
3. **La misma sección `ExpansiveBranch`** del mismo archivo (2026-08-22), hipótesis
   `monotone_gradient`: "its own proof needs an MVT/segment-integral argument, out of this
   WASM Coq.Reals build's scope".

Los tres son, matemáticamente, la MISMA construcción: dado un campo vectorial (o su
Jacobiano) acotado puntualmente en algún sentido a lo largo de todo un conjunto convexo
`K`, integrar/promediar esa cota a lo largo del SEGMENTO entre dos puntos cualesquiera de
`K` para obtener una conclusión global sobre la diferencia `f(x)-f(y)` (Lipschitz,
no-expansividad, cocoercividad — todas formas del mismo argumento del valor medio
vectorial).

# Lo que este proyecto ya tiene, sin conectarlo

**`coq/theories/Proposicion20PrincipioC.v`** (2026-08-21, Proposición 20 parte (c)) mecaniza
EXACTAMENTE esta técnica, de punta a punta, y funciona: `vector_TFC` prueba
`u(v2)-u(v1) = Gammabar·(v2-v1)`, con `Gammabar := ∫₀¹ Gamma(seg(t)) dt` el Jacobiano
promediado a lo largo del segmento `seg(t):=v1+t(v2-v1)`, usando `Coq.Reals.RiemannInt`
(`RiemannInt_P20`, `RiemannInt_P29`, `FTC_P1`, `primitive`, `antiderivative_Ucte`,
`RiemannInt_P10`/`P13`) — confirmado por prueba directa (`Check`/`Search` vía `check.sh`)
que TODO esto carga limpio en el bundle WASM real, no sólo en `coqc` nativo. El propio
encabezado del archivo registra que el riesgo que había hecho diferir esto ("unknown
whether RiemannInt loads under jsCoq") ya no aplica.

Además, `MVT_cor1`/`MVT_cor2`/`MVT_cor3` (el teorema del valor medio ESCALAR de
`Coq.Reals`) ya se usan con éxito en `Pursuit.v`, `RelaxationGlobalContraction.v`, y
`GronwallExponentialDecay.v` — no es una herramienta nueva ni arriesgada en este
toolchain, es una que ya funciona en producción aquí.

# Por qué esto importa: una lema genérico cerraría los tres gaps a la vez

El paso que falta, dicho una sola vez de forma abstracta:

> Dado `b : Vec -> Vec` con Jacobiano `Db(p)` tal que `opnorm2_le d (Db p) 1` para todo
> `p` en el segmento `[x,y]⊂K`, entonces `dist2 (b x) (b y) <= dist2 x y`.

Usando `vector_TFC` (con `u := b`, `Gamma := Db`): `b(x)-b(y) = Dbbar·(x-y)`, donde
`Dbbar := ∫₀¹ Db(seg(t)) dt` es el Jacobiano PROMEDIADO. Falta un solo hecho adicional, no
mecanizado en ningún lado de este proyecto todavía: que `opnorm2_le d (Db p) 1` para todo
`p` en el segmento implica `opnorm2_le d Dbbar 1` para el promedio integral — un argumento
de convexidad/triangular para la integral (tipo "la norma de un promedio no supera el
promedio de las normas"), análogo discreto ya presente en este mismo proyecto vía
`sum_f_R0`-sobre-normas en `BendixsonGeneralDim.v`/`AttentionNonExpansiveGeneralDim.v`,
sólo que en versión continua/integral en vez de suma finita. Necesitaría además una
versión-integral de Cauchy-Schwarz o una cota de comparación (`RiemannInt_P19`) para
`nsq d (RiemannInt F) <= RiemannInt (fun t => nsq d (F t))`-tipo desigualdad — no
trivial, pero tampoco un muro nuevo: es la MISMA familia de argumento que
`weighted_cauchy_schwarz_uncentered` (discreto, cerrado hoy) sólo que integral.

Cerrar ESE lema genérico una sola vez, en un archivo compartido, desbloquearía:
- `DampedWiringKMConvergence.v`'s `jacobian_bound_implies_nonexpansive` (K.3, régimen
  amortiguado, `N` general) — hoy mismo cerrado en su forma abstracta, este sería el
  ÚLTIMO hueco genuino que falta para tener la estabilidad rápida —el umbral rápido-lento, la estabilidad
  global de la capa rápida— sin ninguna hipótesis analítica citada más allá de
  Brouwer/Opial mismos.
- `BaillonHaddadSatiatedConvergence.v`'s `cocoercive_gradient` (Observación 11, rama
  saciada `c<0`).
- La misma sección `ExpansiveBranch`'s `monotone_gradient` (Observación 11, rama `c>0`).

Tres filas de `sources/coq-verification-table.md` (137/138, 151) pasarían de "◐ en alcance,
hipótesis analítica citada" a "⊢ sin más huecos que Brouwer/Opial" con UNA sola pieza de
trabajo nueva, no tres piezas separadas.

# Lo que sigue siendo un muro genuino, no una tarea pendiente

- **Brouwer (1911)**: existencia de punto fijo vía compacidad/continuidad en topología
  general. Sin análogo de "ya lo hicimos una vez para el caso escalar" en este proyecto —
  genuinamente requiere una librería de topología general que este `Coq.Reals`-only build
  no tiene ni tiene camino corto hacia tener. Seguirá citado.
- **Opial (1967)**: convergencia débil de la iteración KM — un argumento de análisis
  funcional (Fejér-monotonía + weak sequential compactness en general; en dimensión finita
  se reduce a algo más tratable, pero no hay intento previo aquí). Más cercano que Brouwer
  pero no hay precedente directo como el de `RiemannInt`/MVT — no se afirma que sea fácil.
- **`attention_nonexpansive_paper`** (el umbral literal $W_q,W_k,W_v,R_E$ del paper) sigue
  siendo un porte mecánico aparte, no relacionado con este hueco — ver
  `sources/wasm-mathcomp-puente-attention-nonexpansive-km-2026-08-24.md`.

# Recomendación de integración

No toca `manuscript/paper.md` (Apéndice K.3/Observación 11 ya citan Brouwer/Opial/
Baillon-Haddad como hipótesis importadas sin nombrar archivos `.v`; este hallazgo no
cambia lo que el paper afirma, sólo el mapa de qué pieza de Coq falta y por qué). Acción
recomendada, no ejecutada en este pase (research, no implementación, según lo pedido):
abrir un nuevo archivo tipo `coq/theories/JacobianSegmentIntegralBound.v` que mecanice el
lema genérico de arriba (`opnorm2_le` puntual en el segmento ⟹ `opnorm2_le` del promedio
integral, vía `vector_TFC` + una desigualdad de comparación de `RiemannInt`), y luego
reemplazar las tres hipótesis citadas arriba por invocaciones concretas de ese lema. Del
mismo tamaño aproximado que el trabajo de hoy (`AttentionNonExpansiveGeneralDim.v`), pero
con mayor apalancamiento: cierra tres filas, no una.

# Actualización 2026-08-24 (mismo día): el lema genérico está construido

El archivo recomendado arriba se escribió el mismo día:
**`coq/theories/JacobianSegmentIntegralBound.v`**, 0 `Admitted`, `coqc` nativo código 0,
`./coq/check.sh` código 0. Resultado central: `gammabar_opnorm2_le` (cota de operador
puntual en el segmento ⟹ cota de operador del Jacobiano promediado, vía polarización —
`∫₀¹nsq(F(t)-w)dt = ∫nsq(F(t))dt - nsq(w) ≥ 0`, sin raíces cuadradas), compuesto con
`vector_TFC` en `nonexpansive_from_jacobian_bound`.

**Lo que esto NO hace todavía**: no se editó ninguno de los tres archivos que citaban la
hipótesis (`DampedWiringKMConvergence.v`, `BaillonHaddadSatiatedConvergence.v`) para
usar este nuevo lema en su lugar. La razón, encontrada al intentar planificar ese cableado:
las tres hipótesis citadas son sobre un `b`/`Gamma` TOTALMENTE ABSTRACTO — **actualizado
2026-08-28**: esto ya sólo es cierto para la atención *softmax*; el paso de gradiente
saciado SÍ tiene fórmula concreta desde 2026-08-27 (`SatiatedMonotoneGradientDischarge.v`'s
`grad p := mv Wq^T (Cbar p)/T`, `WqT k l := Wq l k`, usada literalmente por
`SatiatedDescentLemma.v`/`SatiatedCocoercivityDischarge.v` para cerrar `cocoercive_gradient`
por una ruta DISTINTA a ésta — el lema de descenso de Baillon–Haddad, no el TVM/integral-de-
segmento — así que el propio `cocoercive_gradient` ya no necesita este archivo, pero
`nonexpansive_from_jacobian_bound` sigue sin instanciarse contra esa fórmula concreta si
alguien quisiera esa ruta alternativa en vez de la ya cerrada. `nonexpansive_from_jacobian_
bound` necesita un `Gamma` CONCRETO más una prueba `Hchain` de que ese `Gamma` es
efectivamente el Jacobiano/derivada del mapa real, y AMBAS cosas requieren diferenciar la
fórmula real de la atención *softmax* (o, ya menos urgente para Observación 11 específicamente,
del paso de gradiente `S(x):=x-\tfrac2L\nabla\varphi(x)`, cuya fórmula SÍ es concreta ahora
pero cuya DIFERENCIACIÓN formal en Coq sigue sin mecanizarse), que sigue siendo, en sí mismo,
el hueco YA señalado en múltiples lugares de este proyecto ("la derivación de esa fórmula
—diferenciar la *softmax*— NO se mecaniza"). El hallazgo de este documento seguía siendo
correcto —el muro TVM/integral-de-segmento en sí ya no existe— pero revela un segundo hueco,
más concreto y ya conocido, detrás del primero: cerrar el TVM no cierra automáticamente las
tres filas, sólo remueve el obstáculo que hacía parecer que ni siquiera VALÍA LA PENA
intentar diferenciar la *softmax*, porque "no habría adónde conectarlo" en este toolchain.
Ahora sí hay adónde conectarlo.
