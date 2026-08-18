# Coq Formalization — coverage report (2026-07-15)

## Theory files (`theories/`)

| File | Compiles | Admits | Content |
|---|---|---|---|
| `FieldTheory.v` | OK | 0 | Definiciones 1–2, Observación 1 |
| `PriceAttention.v` | OK | 0 | Observación 1bis (Price + Abel) |
| `Pursuit.v` | OK | 0 | Definiciones 3–4, Observación 2, Proposición 2 |
| `Continuation.v` | OK | 0 | Proposición 3(i, iii–iv), Corolario 1 |
| `Bisimulation.v` | OK | 0 | Lema 1 (pigeonhole) |
| `RouthHurwitzLQ.v` | OK | 0 | 2×2 Routh-Hurwitz criterion (shared by `SlowRuleGameLQ.v`, `LinearAttention.v`) |
| `SlowRuleGameLQ.v` | OK | 0 | Teorema 1 (solo 2×2 RH), Prop. 7(2×2), Prop. 8(i–vi) |
| `BivectorLagrange.v` | OK | 0 | Proposición 9, 10, 11; Lema 3 coeficientes, dimensión `m` general (Parte 2.5: `lift`/`lift_restore`/`lift_restrict`, `wcoef_*`) + acción `m=2` (`iota_*`); lado acción general-m (`Cl(m,0)`) ∅ |
| `Classification.v` | OK | — | Taxonomy types (data) |
| `PeriodicTable.v` | OK | — | Block A/B tables (data) |
| `ThreeReadingTable.v` | OK | — | Vocabulary table (data) |
| `SVDJacobianLyapunov.v` | OK | — | Three-scale ladder (data) |
| `RedQueenIndependence.v` | OK | 0 | RR1/RR2 independence (Gap 3) |
| `LinearAttention.v` | OK | 0 | Free energy definitions, `D>0` |
| `RecursiveSelfImprovement.v` | OK | 0 | RSI ↔ paper bridge, trilemma |
| `RSIRegimeVerificationCircuit.v` | OK | 0 | Arithmetic circuit for regime verification |
| `ZeroKnowledgeProofSystem.v` | OK | 0 | Abstract ZKP proof system + instance |
| `FluctuationDissipation.v` | OK | 0 | `∂behavior/∂N=(1/T)Cov_w(V,C)` (Kubo linear response) — in paper Apéndice C, §6.4 |
| `DiffusionDenoiser.v` | OK | 0 | 2-point Tweedie denoiser = `behavior` (Def. 1) at `T=t` — in paper Apéndice C, §6.4 |
| `Libertad.v` | stub | — | Imports all above; `sanity_check: True` |

## Coverage by paper result

Key: OK proved, PARTIAL partially proved, FAIL not formalized.

| Result | Status | File | Notes |
|---|---|---|---|
| Definiciones 1–4, Obs. 1–1bis | OK | `FieldTheory`, `PriceAttention`, `Pursuit` | |
| Proposición 2 (estimador dos niveles) | OK | `Pursuit.v` | Mean value theorem |
| Proposición 3(i, iii–iv), Corolario 1 | OK | `Continuation.v` | 3(i) cubre ambos casos `ac≥0` (autovalores reales) y `ac<0` (sin autovalor real) |
| Proposición 4 (criterio lineal general `n`) | FAIL | — | Necesita normas de operador |
| Proposición 5 (CA ↔ atención) | FAIL | — | Fuera de alcance (Coq.Reals sin límites) |
| Lema 1 (acotado ⇒ periódico) | OK | `Bisimulation.v` | |
| Lema 2 (regularidad, TFI) | FAIL | — | Necesita teorema función implícita |
| Teorema 1 (estab. local, dim. gral.) | PARTIAL | `SlowRuleGameLQ.v` | Solo 2×2 Routh-Hurwitz |
| Proposición 6 (primer orden) | FAIL | — | |
| Proposición 7 (J = S_J + A) | PARTIAL | `SlowRuleGameLQ.v` | Solo 2×2; cotas Rayleigh ausentes |
| Proposición 7 (LQ cerrada) | OK | `SlowRuleGameLQ.v` | (ii–v) ⊢; (i) y (vi) ∅ |
| Proposición 14 (conflicto AC, nulo en acierto / unitario en error) | OK | `BivectorLagrange.v` | Vía identidad de Lagrange, dimensión general |
| Proposición 18 (simetría κ) | OK | `BivectorLagrange.v` | |
| Proposición 19 (Lagrange) | OK | `BivectorLagrange.v` | |
| Proposición 13 (bivector, dimensión general) | PARTIAL | `BivectorLagrange.v` | `m=2` ⊢ (`det/tr` + estabilización giroscópica: `det_splits_symmetric_plus_omega_sq`, `gyroscopic_stabilization_threshold`); partes (ii)–(v) de $m\ge3$ ∅ |
| Proposiciones 12, 15, 16, 17 (Poincaré–Bendixson, ortonormalidad, métrica de Kantorovich, trayectorias) | PARTIAL | — | 12 ∅ (Poincaré–Bendixson); 15–17 ∅ (análisis real con exponenciales/series, ver fila 28 de `sources/coq-verification-table.md`) |
| Hecho 5 (Borkar) | « | `SlowRuleGameLQ.v` | Registrado como `True` (importado) |
| Lema 3 (bivector ↔ antisim.) | PARTIAL | `BivectorLagrange.v` | Coeficientes dimensión general `m` ⊢ (Parte 2.5: `lift`/`lift_restore`/`lift_restrict`, `wcoef_*`); acción general-m (`Cl(m,0)`) ∅; acción `m=2` ⊢ |

## What remains unformalized (by design)

These results are not in Coq.Reals' scope and are explicitly declared as
open problems or imported results in the paper:

- **Proposición 4**: operator norms / Gelfand's formula — needs MathComp
- **Proposición 5**: limit `T → 0⁺` of softmax — needs real analysis
- **Lema 2**: implicit function theorem — needs multivariable calculus
- **Teorema 1 (general n)**: Lyapunov equation — needs matrix analysis
- **Proposiciones 12–17**: bivector algebra, Gram dominance — needs advanced linear algebra

These gaps are not omissions; they are the project's declared frontier
between what is mechanized and what is paper-only.
