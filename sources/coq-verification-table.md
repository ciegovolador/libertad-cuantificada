src: referencia
title: Tabla de verificación Coq — extraída del paper
o/: T1 (plan-fix.md 1.5)

## Convenciones

⊢ = demostrado en Coq · ◐ = parcialmente demostrado · ∅ = no formalizado

## Tabla

| Resultado | Coq | Nota |
|---|---|---|
| Definiciones 1–4, Obs. 1, 7 | `FieldTheory.v`, `PriceAttention.v`, `Pursuit.v` | ⊢ |
| Proposición 1 (estimador dos niveles) | `Pursuit.v` | ⊢ |
| Proposición 2(iii–iv), Corolario 1 | `Continuation.v` | ⊢ (eje γ completo; 2(i): `ac≥0` ⊢, `ac<0` probado sin autovalores reales) |
| Proposición 3 (criterio lineal general `n`) | — | ∅ necesita normas de operador |
| Proposición 9 (CA ↔ atención, `T→0`) | — | ∅ fuera del alcance de Coq.Reals |
| Lema 2 (acotado ⇒ periódico) | `Bisimulation.v` | ⊢ |
| Proposición 6 (independencia de las dos Reina Roja) | `RedQueenIndependence.v` | ⊢ caso LQ, testigos explícitos ambas direcciones |
| Lema 1 (regularidad, TFI) | — | ∅ necesita teorema función implícita |
| Teorema 1 (estab. local, dim. gral.) | `Stage4.v` | ◐ solo 2×2 Routh-Hurwitz |
| Proposición 4 (primer orden) | — | ∅ |
| Proposición 5 (J = S_J + A) | `Stage4.v` | ◐ solo 2×2; cotas Rayleigh cociente ausentes |
| Proposición 7 (LQ cerrada) | `Stage4.v` | ◐ incisos (ii–v) ⊢; (i) y (vi) ∅ |
| Proposición 14 (conflicto AC) | `BivectorLagrange.v` | ⊢ vía identidad de Lagrange, dimensión general |
| Proposición 16 (simetría κ) | `BivectorLagrange.v` | ⊢ |
| Proposición 17 (Lagrange) | `BivectorLagrange.v` | ⊢ |
| Proposiciones 8, 10–13, 15 (bivector, Gram) | — | ∅ |
| Hecho 5 (Borkar, importado) | `Stage4.v` | « `True` (registro honesto) |
| Lema 3 (bivector ↔ antisim.) | `BivectorLagrange.v` | ◐ solo `m=2` |
| Respuesta/susceptibilidad (Apéndice C, fluctuación-disipación) | `FluctuationDissipation.v` | ⊢ `N,V,C` escalares, `n` regiones general; caso vectorial no probado en Coq |
| Denoiser de difusión = atención (Apéndice C) | `DiffusionDenoiser.v` | ⊢ caso `N=2`; caso `N` general citado (Efron 2011; Ramsauer et al. 2020), no probado aquí |
| Desigualdad de Gibbs / filtro KL-óptimo (Apéndice C, $b=\arg\min_q D_{KL}(q\|p)+\ldots$, igualdad syss $q=w$) | `GibbsVariationalKL.v` | ⊢ caso `R=2`, 0 `Admitted`; caso `R` general no mecanizado aquí |
| Observación 5 (criterio exacto (H1), `N=2`) | `HopfieldResidualInstability.v`, `H1ExactCriterionN2.v` | ⊢ caso `N=2` completo (ambos casos $V_+\gtrless V_-$); `N` general abierto |
| `sources/h1-general-n-covarianza-negativa.md`: estabilidad local en un punto fijo, $R$ general (caso escalar) — $\mathrm{Cov}_w(V,C)<0$ generaliza $V_+<V_-$ de Observación 5 | `FluctuationDissipation.v` (`local_stability_from_negative_covariance`) | ⊢ completo, 0 `Admitted`; verificado dos formas independientes (reduce a Obs. 5 para $R=2$; consistente con `H1MultiplicityN3.v` para $R=3$ vía derivación distinta). **◐** en alcance: sólo estabilidad local de un punto fijo ya existente, no existencia ni globalidad; caso escalar ($d=1$) únicamente |
| §4.5.10 (nota: la inestabilidad de Obs. 5 no generaliza a `R≥3`) | `HopfieldResidualInstabilityN.v` | ⊢ contraejemplo racional `N=3`, mismo patrón centrado, localmente estable |
| Apéndice K.3 (régimen amortiguado, no-expansividad + contracción) | `AttentionNonExpansive.v`, `RelaxationContraction.v`, `RelaxationGlobalContraction.v` | ⊢ caso `N=2`: no-expansividad de $b$, cota de contracción uniforme, y contracción de Banach global + convergencia geométrica (vía TVM); `N` general (Brouwer + Opial) citado y derivado en `sources/`, no mecanizado |
| Apéndice K.3 (régimen amortiguado, `N` general: por qué vale la condición de no-expansividad) | `PopoviciuVarianceBound.v` | ◐ desigualdad de Popoviciu ⊢ + Cauchy-Schwarz ponderada ⊢ (ambas `sum_f_R0`, sin librería externa); empaquetado como norma de operador (sup sobre vectores unitarios) ∅ — necesitaría una librería de álgebra lineal que este proyecto no carga |
| §4.5.9 (multiplicidad de (H1) a `N≥3`: clasificación de estabilidad sin valor exacto de la raíz) | `H1MultiplicityN3.v` | ◐ instancia `N=3` ($C=(-1,0,1)$, $V=(-1,10,-1)$): clasificación **⊢** (todo punto fijo positivo estable, todo negativo inestable, para cualquier raíz, sin computar el valor transcendente); existencia de las raíces **∅** en Coq (IVT no intentado — sin precedente en este proyecto —, descansa en verificación numérica externa, $\sim10^{-17}$) |
| §4.5.9 ($V=C$, autoatención pura: $\mathrm{Cov}_w(V,C)\to\mathrm{Var}_w(V)\ge0$, generaliza el Caso A de Observación 5 a cualquier $N$) | `PopoviciuVarianceBound.v` (sección `WeightedCauchySchwarz`) | ⊢ caso escalar, `N` general (reusa `wvarZ_nonneg`, sin librería nueva); versión matricial `d>1` **∅** — mismo hueco de álgebra lineal ya catalogado en la fila de arriba |
| `sources/anti-tied-read-h1-y-reina-roja.md` (no en `paper.md`): lectura anti-atada $C_i=-\kappa V_i$ ($\kappa>0$) — mirror de signo de la fila anterior, $\mathrm{Cov}_w(V,C)=-\kappa\,\mathrm{Var}_w(V)\le0$, y estabilidad local encadenada para $R$ general | `FluctuationDissipation.v` (`anti_tied_read_fdr_is_negative_dispersion`, `anti_tied_read_unit`, `anti_tied_read_covariance_nonpos`, `anti_tied_read_local_stability`) | ⊢ completo, 0 `Admitted`, caso escalar; añadido 2026-08-01. **◐** en alcance, igual que la fila `local_stability_from_negative_covariance`: sólo signo de la respuesta lineal y estabilidad local de un punto fijo ya existente — no existencia, unicidad ni estabilidad global (los otros dos tercios de (H1)) |
| Disonancia §9.3/§9.7 (`sources/disonancia-reglas.md`, no en `paper.md`): rango$(D\Phi(p^*))=7$ de 8, y la dirección de codimensión-1 perdida coincide exactamente con $\nabla(A_{PP}-A_{EE})$ — **corregido 2026-07-28: $A_{PP}-A_{EE}\equiv0$ demostrado (Clairaut, §8.2), esta fila describe un funcional que resultó trivial; el hallazgo correcto (rango$(A_{PE})\le1$ bajo $S_J=0$) vive en §8.5, mismo estatus Coq** | — | ∅ — dos huecos, no uno: (i) $p^*$ sólo se conoce numéricamente (salida de un optimizador, $\sim10^{-9}$–$10^{-15}$ de precisión), sin forma cerrada que llevar a Coq; (ii) no hay librería de rango/SVD en este proyecto, mismo hueco de álgebra lineal de la fila anterior. No intentado — sería fabricar precisión que no existe, no un gap por descuido |
| Disonancia §8.2 (corrección): $A_{PP}\equiv A_{EE}\equiv0$ siempre, para cualquier $D,Q$ ($Q$ simétrica) — el hecho algebraico detrás del argumento de Clairaut | `DisonanciaBlockSymmetry.v` | ⊢ completo — identidad para **todo** $D,Q$ simultáneamente (no una instancia numérica ni un punto fijo particular), 0 `Admitted`, 3 `Qed` |
| `sources/disonancia-rango-ape-demostrado.md`: $Q\neq0\land D^\top QD=0\Rightarrow\det D=0$ — el paso más difícil de la cadena que prueba rango$(A_{PE})\le1$ bajo $S_J=0$ (cierra §8.5-§8.6) | `CongruenceForcesSingular.v` | ⊢ el paso algebraico central (3 identidades `ring` + teorema + contrapositiva), 0 `Admitted`, 5 `Qed`. **◐** en la cadena completa: rango$(XY)\le$rango$(X)$ y la sustitución final a $A_{PE}=J_{PE}$ son álgebra elemental verificada a mano, no mecanizada — mismo hueco de librería de rango que las filas anteriores |
| Observación 8 (`sources/red-de-s-dinamica-subjetividad.md`): cómo cambia `S` — descomposición diacrónica de Price/Abel ($\Delta b=R\cdot\mathrm{Cov}(\Delta w,V)+\sum_iw_i'\Delta V_i$), término de selección = fluctuación-disipación | `PriceAttention.v` (`abel_identity`, preexistente) | ⊢ completo, 0 `Admitted`; genérico en cualquier peso $w\ge0$ con $\sum w=1$ (no específico a *softmax*) |
| `sources/red-de-s-dinamica-subjetividad.md` §3: $\mathrm{Var}_w(V)=\tfrac12\sum_{i,j}w_iw_j\|V_i-V_j\|^2$ (identidad de Gini) y, bajo lectura atada $W_v=W_k$, $\mathrm{Cov}_w(V,C)=\mathrm{Var}_w(V)$ — la métrica del Addendum a H.9 como longitud-de-arista de la red de `S` | `FluctuationDissipation.v` (`var_eq_half_mean_pairwise`, `tied_read_fdr_is_edge_dispersion`) | ⊢ completo, 0 `Admitted`, caso escalar; añadido 2026-07-30 |
