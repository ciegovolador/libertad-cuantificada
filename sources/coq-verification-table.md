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
