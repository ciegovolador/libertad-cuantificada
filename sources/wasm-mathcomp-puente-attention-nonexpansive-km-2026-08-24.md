src: investigación + mecanización propia (Claude Code, sesión 2026-08-24)
title: El puente WASM/mathcomm para Apéndice K.3 (N general) — attention_nonexpansive
  portado a Coq.Reals y ensamblado con el combinador Krasnoselskii-Mann
o/: Claude Code

# Contexto

`TODOS.md` (entrada del 2026-08-21, ítem 1) y `sources/coq-verification-table.md` (filas
137/138) flagean el mismo hueco desde hace tres días: el combinador genérico
"no-expansiva ⟹ punto fijo + convergencia KM" (`coq/theories/KrasnoselskiiMannConvergence.v`,
`km_existence_and_convergence`) está **⊢**, y la cota de no-expansividad concreta para
softmax attention en dimensión general (`coq/theories_native/OperatorNormAttention.v`,
`attention_nonexpansive`/`attention_nonexpansive_paper`) también está **⊢** — pero viven en
toolchains de Coq incompatibles (WASM/jsCoq `Coq.Reals` puro vs. nativo mathcomm) y nunca se
habían compuesto en un solo teorema ensamblado. El propio `TODOS.md` ya identificaba la
técnica correcta: "Same kind of port `LyapunovRayleighSandwich.v` already did once for the
Teorema 1 certificate — precedent exists, not a new technique."

# Qué se hizo

**Archivo nuevo 1: `coq/theories/AttentionNonExpansiveGeneralDim.v`.** Re-deriva (no
importa — los toolchains son incompatibles) la cadena completa de
`OperatorNormAttention.v` — `opnorm2_le_cov`, `attention_nonexpansive` — en el vocabulario
`dotp`/`nsq`/`mv`/`opnorm2_le` de `coq/theories/BendixsonGeneralDim.v`, dimensión `d`
general y número de regiones `m` general en ambos casos (sin restricción a `N=2`, a
diferencia de `AttentionNonExpansiveGeneralDim.v`'s primo `AttentionNonExpansive.v`, que
usa una reparametrización `tanh` cerrada específica de `N=2`). Piezas nuevas necesarias
que no existían en el lado WASM:
- `weighted_cauchy_schwarz_uncentered`: Cauchy-Schwarz ponderado SIN centrar (deviaciones
  ya centradas de antemano, `v_j := V_j-V̄`, `c_j := C_j-C̄`) — distinto del
  `weighted_cauchy_schwarz` CENTRADO ya existente en `PopoviciuVarianceBound.v`
  (construido sobre `wmeanZ`), que no encaja aquí.
- `covmat`/`varv`/`varc`/`cov_mul`/`opnorm2_le_cov`: la versión matricial `d>1` de la cota
  de covarianza, espejo entrada-por-entrada de la prueba mathcomm original.
- `mmul`/`mscale`/`mv_mmul`/`mv_mscale`/`opnorm2_le_mul`/`opnorm2_le_scale`: álgebra de
  composición/escalado de matrices — `BendixsonGeneralDim.v` sólo necesitaba `opnorm2_le`
  para una matriz fija, nunca composición, así que esto tampoco existía.
- `attention_nonexpansive`: el umbral abstracto — dado `opnorm2_le d Wq bq` y
  `Var_w(V)Var_w(C)·b_q ≤ T²`, la Jacobiana escalada `(1/T)Cov_w(V,C)W_q` es no-expansiva.

0 `Admitted`, verificado con `coqc` nativo (código 0) Y con
`./coq/check.sh theories/AttentionNonExpansiveGeneralDim.v` (código 0, el bundle WASM/jsCoq
real que usan los lectores).

**Archivo nuevo 2: `coq/theories/DampedWiringKMConvergence.v`.** El teorema ensamblado:
compone `attention_nonexpansive` (arriba) con el combinador Krasnoselskii-Mann para dar
existencia de punto fijo + convergencia KM del régimen amortiguado, dimensión general,
condicionado al umbral algebraico del paper sobre `T`. Detalle técnico no trivial: NO se
pudo hacer `Require Import Libertad.KrasnoselskiiMannConvergence.` directamente —
`check.sh` infla las dependencias como código fuente plano (sin espacios de nombres de
módulo, a diferencia de `coqc` nativo), y `KrasnoselskiiMannConvergence.v` declara su
propio par `dotp`/`nsq` de nivel superior, independiente del de `BendixsonGeneralDim.v` —
al combinar ambos archivos el inflado plano choca en "`dotp already exists`". Mismo
problema que `coq/theories/BaillonHaddadSatiatedConvergence.v` ya documentó y resolvió a su
manera ("Redefined locally rather than [requiring cross-file]"): la máquina de iteración
KM (`vsub`/`vadd`/`vscal`/`dist2`/`maps_into`/`nonexpansive`/`km_iter`/`km_converges_to`/
`km_existence_and_convergence`) se re-deriva localmente dentro de
`DampedWiringKMConvergence.v`, contra el `dotp d`/`nsq d` YA importado de
`BendixsonGeneralDim.v`, en vez de declarar un segundo par independiente. Mismo contenido,
misma prueba, mismas citas (Brouwer/Opial), sólo restated contra un `dotp`/`nsq`
compartido. 0 `Admitted`, `coqc` nativo código 0, `check.sh` código 0.

# Alcance honesto — qué NO se cerró

Tres hipótesis quedan citadas, no derivadas, mismo estatus que Hecho 5/Borkar y la
existencia de `P≻0`:
1. **Brouwer, Opial** — igual que siempre en este proyecto, teoría de topología clásica
   fuera de alcance de `Coq.Reals`.
2. **`jacobian_bound_implies_nonexpansive`** — el paso "cota de norma de operador sobre el
   Jacobiano en `K` ⟹ `b` mismo es no-expansiva en `K`" (un argumento de teorema del valor
   medio multivariante) — cálculo general que este proyecto no tiene (sin
   mathcomp-analysis). El propio encabezado de `AttentionNonExpansiveGeneralDim.v` ya
   señalaba este hueco exacto; aquí se convierte en una hipótesis explícita y nombrada en
   el sitio de instanciación, no en un hueco tácito.
3. **`attention_nonexpansive_paper` (el umbral LITERAL del paper, con `W_q,W_k,W_v,R_E`
   concretos) sigue sin portar.** Sólo se portó la forma ABSTRACTA (`attention_nonexpansive`,
   con `bq` genérico dado por hipótesis `opnorm2_le d Wq bq`). La instanciación completa
   necesita además `Vv`/`Cc`/`Vbar`/`Cbar`/`varv_bound`/`varc_bound` (la cota de varianza
   CENTRADA por el segundo momento, `var_le_second_moment`/`varv_centered_le` en el
   original mathcomm) — una pieza más de porte, del mismo tamaño aproximado que lo hecho
   hoy, dejada explícitamente para una sesión futura en vez de forzarla aquí.

# Recomendación de integración

**Fila 137 de `sources/coq-verification-table.md`**: actualizar — "el puente WASM/mathcomp
sigue sin tender" ya no es cierto para la forma abstracta; el puente para la forma
CONCRETA del paper (fila 138) sigue pendiente. **Fila 138**: igual, aclarar que el porte
mathcomm→WASM está hecho para `attention_nonexpansive` pero no aún para
`attention_nonexpansive_paper`. **`TODOS.md` ítem 1**: marcar la mitad estructural como
CERRADA (2026-08-24), dejar la instanciación concreta del umbral del paper como el
remanente explícito. No toca `manuscript/paper.md` — Apéndice K.3 ya cita el resultado en
prosa sin depender de qué archivo `.v` concreto lo mecaniza; no hay afirmación nueva que
el texto del paper necesite para reflejar este cierre parcial.

# Actualización 2026-08-25: el remanente (forma LITERAL) también cerrado

El "remanente explícito" de arriba —portar `attention_nonexpansive_paper` con
`Wq,Wk,Wv,R_E` concretos— se cerró el día siguiente:
**`coq/theories/AttentionNonExpansivePaperThreshold.v`**, 0 `Admitted`, `coqc` nativo y
`./coq/check.sh` ambos código 0. Necesitó una pieza que el lado WASM no tenía todavía:
`var_le_second_moment` — la cota clásica "varianza centrada ponderada $\le$ segundo
momento" ($\mathrm{Var}_w(u)\le E_w[u^2]$ cuando los pesos suman 1), probada vía
polarización (mismo estilo sin raíces cuadradas que el resto de este proyecto:
$\sum_j w_j\|u_j-\bar u\|^2 = \sum_j w_j\|u_j\|^2 - \|\bar u\|^2 \le \sum_j w_j\|u_j\|^2$).
Con esa pieza, `Vv/Cc/Vbar/Cbar/varv_bound/varc_bound` se ensamblan directamente contra
`AttentionNonExpansiveGeneralDim.v`'s propio `covmat`/`varv`/`varc`/`attention_nonexpansive`
—ese archivo ya esperaba vectores "ya centrados", exactamente lo que este nuevo archivo
provee—, y `attention_nonexpansive_paper` cierra el umbral literal del paper, dimensión
general, en el mismo pase.

**La formalización Coq del cableado amortiguado en dimensión general queda completa**
(el ítem que `reviews/deep-review-integrated-findings-2026-08-24.md` nombraba D3). No
queda ningún porte mathcomm→WASM pendiente para Apéndice K.3;
lo único que sigue **∅**, sin cambios, es diferenciar la propia *softmax* (la derivación
de $D_pb=\tfrac1T\mathrm{Cov}_w(V,C)W_q$) y el paso no-expansividad→convergencia aplicado
a un Jacobiano concreto (ver `sources/mvt-segmento-hueco-convergente-2026-08-24.md`) —
ambos huecos preexistentes, no nuevos, y de una clase distinta (cálculo diferencial real,
no álgebra lineal).

**`manuscript/paper.md` queda desactualizado en un detalle, sin tocar a propósito**: el
pase de ediciones bloqueantes ("P0" en el review) del 2026-08-25 (mismo día, horas antes de este cierre) añadió una cláusula a
§6.4 marcando el umbral literal como **∅** — cierto quand se escribió, falso ahora. No se
re-edita en esta sesión (regla vigente: el paper se toca al final, deliberadamente, no de
forma reactiva a mitad de una sesión de Coq). Queda anotado en `TODOS.md` para quien
retome el paper.
