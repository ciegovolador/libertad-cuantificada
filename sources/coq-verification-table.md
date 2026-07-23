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
