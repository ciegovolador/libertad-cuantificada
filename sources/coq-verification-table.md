src: referencia
title: Tabla de verificación Coq — extraída del paper
o/: T1 (plan-fix.md 1.5)

## Convenciones

⊢ = demostrado en Coq · ◐ = parcialmente demostrado · ∅ = no formalizado

## Tabla

| Resultado | Coq | Nota |
|---|---|---|
| Definiciones 1–4, Obs. 1–1bis | `FieldTheory.v`, `PriceAttention.v`, `Pursuit.v` | ⊢ |
| Proposición 2 (estimador dos niveles) | `Pursuit.v` | ⊢ |
| Proposición 3(iii–iv), Corolario 1 | `Continuation.v` | ⊢ (eje γ completo; 3(i): `ac≥0` ⊢, `ac<0` probado sin autovalores reales) |
| Proposición 4 (criterio lineal general `n`) | — | ∅ necesita normas de operador |
| Proposición 5 (CA ↔ atención, `T→0`) | — | ∅ fuera del alcance de Coq.Reals |
| Lema 1 (acotado ⇒ periódico) | `Bisimulation.v` | ⊢ |
| Proposición 18 (independencia de las dos Reina Roja) | `RedQueenIndependence.v` | ⊢ caso LQ, testigos explícitos ambas direcciones |
| Lema 2 (regularidad, TFI) | — | ∅ necesita teorema función implícita |
| Teorema 1 (estab. local, dim. gral.) | `Stage4.v` | ◐ solo 2×2 Routh-Hurwitz |
| Proposición 6 (primer orden) | — | ∅ |
| Proposición 7 (J = S_J + A) | `Stage4.v` | ◐ solo 2×2; cotas Rayleigh cociente ausentes |
| Proposición 8 (LQ cerrada) | `Stage4.v` | ◐ incisos (ii–v) ⊢; (i) y (vi) ∅ |
| Proposición 9 (conflicto AC) | `BivectorLagrange.v` | ⊢ vía identidad de Lagrange, dimensión general |
| Proposición 10 (simetría κ) | `BivectorLagrange.v` | ⊢ |
| Proposición 11 (Lagrange) | `BivectorLagrange.v` | ⊢ |
| Proposiciones 12–17 (bivector, Gram) | — | ∅ |
| Hecho 5 (Borkar, importado) | `Stage4.v` | « `True` (registro honesto) |
| Lema 3 (bivector ↔ antisim.) | `BivectorLagrange.v` | ◐ solo `m=2` |
| Respuesta/susceptibilidad (Apéndice C, fluctuación-disipación) | `FluctuationDissipation.v` | ⊢ `N,V,C` escalares, `n` regiones general; caso vectorial no probado en Coq |
| Denoiser de difusión = atención (Apéndice C) | `DiffusionDenoiser.v` | ⊢ caso `N=2`; caso `N` general citado (Efron 2011; Ramsauer et al. 2020), no probado aquí |
| Observación 9 (criterio exacto (H1), `N=2`) | `HopfieldResidualInstability.v`, `H1ExactCriterionN2.v` | ⊢ caso `N=2` completo (ambos casos $V_+\gtrless V_-$); `N` general abierto |
| §4.5.10 (nota: la inestabilidad de Obs. 9 no generaliza a `R≥3`) | `HopfieldResidualInstabilityN.v` | ⊢ contraejemplo racional `N=3`, mismo patrón centrado, localmente estable |
| §4.5.7bis (régimen amortiguado, no-expansividad + contracción) | `AttentionNonExpansive.v`, `RelaxationContraction.v`, `RelaxationGlobalContraction.v` | ⊢ caso `N=2`: no-expansividad de $b$, cota de contracción uniforme, y contracción de Banach global + convergencia geométrica (vía TVM); `N` general (Brouwer + Opial) citado y derivado en `sources/`, no mecanizado |
| §4.5.7bis (régimen amortiguado, `N` general: por qué vale la condición de no-expansividad) | `PopoviciuVarianceBound.v` | ◐ desigualdad de Popoviciu ⊢ + Cauchy-Schwarz ponderada ⊢ (ambas `sum_f_R0`, sin librería externa); empaquetado como norma de operador (sup sobre vectores unitarios) ∅ — necesitaría una librería de álgebra lineal que este proyecto no carga |
| §4.5.9 (multiplicidad de (H1) a `N≥3`: clasificación de estabilidad sin valor exacto de la raíz) | `H1MultiplicityN3.v` | ◐ instancia `N=3` ($C=(-1,0,1)$, $V=(-1,10,-1)$): clasificación **⊢** (todo punto fijo positivo estable, todo negativo inestable, para cualquier raíz, sin computar el valor transcendente); existencia de las raíces **∅** en Coq (IVT no intentado — sin precedente en este proyecto —, descansa en verificación numérica externa, $\sim10^{-17}$) |
| §4.5.9 ($V=C$, autoatención pura: $\mathrm{Cov}_w(V,C)\to\mathrm{Var}_w(V)\ge0$, generaliza el Caso A de Observación 9 a cualquier $N$) | `PopoviciuVarianceBound.v` (sección `WeightedCauchySchwarz`) | ⊢ caso escalar, `N` general (reusa `wvarZ_nonneg`, sin librería nueva); versión matricial `d>1` **∅** — mismo hueco de álgebra lineal ya catalogado en la fila de arriba |
| Disonancia §9.3/§9.7 (`sources/disonancia-reglas.md`, no en `paper.md`): rango$(D\Phi(p^*))=7$ de 8, y la dirección de codimensión-1 perdida coincide exactamente con $\nabla(A_{PP}-A_{EE})$ — **corregido 2026-07-28: $A_{PP}-A_{EE}\equiv0$ demostrado (Clairaut, §8.2), esta fila describe un funcional que resultó trivial; el hallazgo correcto (rango$(A_{PE})\le1$ bajo $S_J=0$) vive en §8.5, mismo estatus Coq** | — | ∅ — dos huecos, no uno: (i) $p^*$ sólo se conoce numéricamente (salida de un optimizador, $\sim10^{-9}$–$10^{-15}$ de precisión), sin forma cerrada que llevar a Coq; (ii) no hay librería de rango/SVD en este proyecto, mismo hueco de álgebra lineal de la fila anterior. No intentado — sería fabricar precisión que no existe, no un gap por descuido |
| Disonancia §8.2 (corrección): $A_{PP}\equiv A_{EE}\equiv0$ siempre, para cualquier $D,Q$ ($Q$ simétrica) — el hecho algebraico detrás del argumento de Clairaut | `DisonanciaBlockSymmetry.v` | ⊢ completo — identidad para **todo** $D,Q$ simultáneamente (no una instancia numérica ni un punto fijo particular), 0 `Admitted`, 3 `Qed` |
| `sources/disonancia-rango-ape-demostrado.md`: $Q\neq0\land D^\top QD=0\Rightarrow\det D=0$ — el paso más difícil de la cadena que prueba rango$(A_{PE})\le1$ bajo $S_J=0$ (cierra §8.5-§8.6) | `CongruenceForcesSingular.v` | ⊢ el paso algebraico central (3 identidades `ring` + teorema + contrapositiva), 0 `Admitted`, 8 `Qed`. **◐** en la cadena completa: rango$(XY)\le$rango$(X)$ y la sustitución final a $A_{PE}=J_{PE}$ son álgebra elemental verificada a mano, no mecanizada — mismo hueco de librería de rango que las filas anteriores |
