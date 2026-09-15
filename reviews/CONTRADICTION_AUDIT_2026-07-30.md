# Contradiction & Definition-Before-Use Audit

**Date:** 2026-07-30  
**Paper lines:** 3527  
**Method:** Three fresh independent reads: (1) body lines 1–1142, (2) lines 1142–1482, (3) appendices 1482–3527. All findings verified against source.

---

## Critical (1)

### 1. H.7 period/frequency asymptotic inversion (self-contradiction)

**Lines 2357, 2368–2370**

H.7 states:
> `ω_cycle = √(2/Δ_fast) = √(2/(1−α_fast·β_fast))` — frequency
> period = `2π/ω_cycle = 2π·√(Δ_fast/2)` → as `ρ → 1`, period → **0** (correct: frequency diverges, period vanishes)

But lines 2368–2370 say:
> "el período del ciclo lento debería **divergir** en el límite LQ cuando `β_fast−α_fast → 2` (i.e. `Δ_fast → 0`), escalando como `(1−ρ²)^{−1/2}`"

This is wrong: `(1−ρ²)^{−1/2}` is the **frequency** asymptote, not the period. Period `= 2π/ω_cycle` = `2π·√(Δ_fast/2)` which → **0** as `Δ_fast → 0`. The text has period and frequency swapped. The surrounding discussion (lines 2364–2385) discusses the cycle-splitting limit and relies on this asymptotic behavior; the inversion undermines the physical argument.

---

## Major (4)

### 2. `R_E^2` used without definition

**Line 993** (inside §4.5.7bis):
> "$T \ge \|W_q\|\|W_k\|\|W_v\|\,R_E^2$ (Opial, 1967)"

`R_E` is never defined in the paper. From context (Theorem of Opial, 1967 about contraction constants) it is likely a bound on the environment regions `‖e_i‖`, but the symbol is introduced silently. A reader cannot verify or understand the condition.

### 3. `G` used before definition

**Line 1012** (Observación 7):
> "$G \neq 0$ (Proposición 12(i); si $G = 0$ entonces $A \equiv 0$ para todo $K$)"

`G = ∇²_{θx}ℱ` is formally introduced at **line 1031** (Proposición 17, 19 lines later). The Observación 7 text uses the symbol and cites a future Proposition, but does not define the symbol itself at first use.

### 4. §4.5.10 table marks (H1) "Abierta" — contradicted by Observación 9

**Table line 1070**: (H1) → "**Abierta**" (open, unproven)
**Observación 9 line 1092**: (H1) "es **falsa** ahí" — proven false for R=2, V₊ > V₋

The table suggests no resolution exists. The paper itself resolves (H1) for this subcase negatively. The surrounding prose (#4.5.7bis table line 993 correctly marks it "Falsa en el ejemplo trabajado") but the main hypothesis table at §4.5.10 uses a different, softer status. Three conflicting phrasings appear across the paper:

| Location | Lines | Status |
|---|---|---|
| §4.5 Alcance | 578 | "(H1) es, de hecho, **falsa**" (overgeneral — sounds global) |
| §4.5.10 table | 1070 | "**Abierta**" (suggests no known result) |
| §4.5.7bis table | 993 | "**Falsa** en el ejemplo trabajado (Observación 9)" (most precise) |
| Observación 9 | 1092 | "es falsa **ahí**" (correctly scoped) |

### 5. Lema 2 cited for "contracción local en θ" — imprecise

**Line 1071**:
> "El mapa $F(x;\theta)$ con *softmax* es una contracción local en $\theta$ (Lema 2)"

Lema 2 (lines 651–664) proves regularity (Lipschitz, $C^1$) and sensitivity of the equilibrium $x^*(\theta)$. It does **not** state or prove that $F$ is a contraction in $\theta$. The equivalence "$F(x;\theta)$ contraction in $\theta$ ⇔ $D_\theta x^*$ exists" would require additional reasoning not present in Lema 2. The citation is imprecise.

---

## Minor (8)

### 6. Resumen vs. §4.5 Alcance — different names for the "closing" regimes

**Resumen line 22**: "Dos regímenes lo cierran por completo —el **núcleo linealizado** (§4.5.7) y, con el mismo núcleo softmax real, un **cableado amortiguado** (§4.5.7bis)"
**§4.5 Alcance line 574**: "Dos instancias sí lo satisfacen y cierran el teorema por completo: el **caso LQ** (Proposición 8) y, con el mismo núcleo softmax, el **régimen amortiguado**"

One says "linealizado," the other says "LQ." They describe the same thing (linealización → LQ), but the label change and "régimen" vs. "instancia" can confuse.

### 7. μ'/λ' ratio asserted without derivation

**Table line 346**: assigns the perception-route coupling as "μ'/λ'" with gloss "la cultura moldea la subjetividad (memes como priors)". λ' and μ' were introduced in §2.2 as individual EMA parameters. Their ratio is used as a meaningful dynamic quantity but never derived or shown to have that interpretation.

### 8. Λ = 0 in Resumen without caveats from the body

**Lines 99–101**: Resumen presents Λ = 0 as the nonlinear threshold at the same level as ρ(J) = 1.
**Lines 480–489**: Body clarifies that Λ = ln ρ(J) only at a hyperbolic fixed point, and Λ > 0 does not separate chaos from escape. The summary omits these caveats.

### 9. §5 item 1(c) omits Poincaré–Bendixson caveat

**Line 1156‑1158**: §5 mentions "[Proposición 15] excluye la posibilidad de caos acotado para $m=2$" without the caveat from lines 1118–1121 that PB **requires isolated equilibria** — if equilibria form a continuum, the $\omega$-limit set may be that continuum, a case "declarado explícitamente sin cubrir." §5 oversimplifies.

### 10. "sin remedio" — rhetorical overstatement vs. adjacent text

**Line 1208–1210**: "el régimen rotacional $A\neq0$ diagnosticado aquí **sin remedio**"
But the next sentence notes that Balduzzi's Symplectic Gradient Adjustment (external) *does* stabilize it, and the paragraph ends by citing "tres curas propuestas externas." The rhetorical "sin remedio" conflicts with the paper's own report that remedies exist (outside scope).

### 11. Proposición 5: "semi-conjugación" vs. "conjugación exacta"

**§6.1 item 6 (line 1298–1300)**: claims "**tasa de convergencia y un umbral $T^\star$ de conjugación exacta**" (exact equivalence at a threshold).
**§6.1 item 9 (line 1320)**: describes the same result as "**semi**-conjugación —bisimulación funcional— construida" (not full equivalence).
Both describe Proposición 5. "Semi-conjugación" and "conjugación exacta" are different formal claims. They may be compatible (semi-conjugacy up to a threshold), but the two phrasings point in opposite directions without reconciliation.

### 12. Duplicate notation tables (Appendix A ≈ Appendix J)

Appendix A (line 1482) and Appendix J (line 2756) are two partial notation tables covering overlapping symbols. Some collision notes appear only in one:
- App J has "$T$ (temperatura) ≠ $T$ (tiempo de viaje; no se usa)"
- App A has "$ℱ \neq Φ$ (potencial)" (but Φ is never used)
- App J includes "$\Gamma$" (covarianza cruzada) — never instantiated in text

If one is updated and the other isn't, they will silently diverge.

### 13. H.9' prime suffix — non-standard subsection naming

**Line 2445**: "**H.9'**" is the only section label with a prime suffix in the entire paper. It is one depth level within H.9 and could confuse navigation (what is H.9 vs. H.9'?).

### 14. Forward reference to H.15 from Appendix C

**Lines 1633, 1637**: Appendix C tells the reader a topic "se desarrolla en el Apéndice H.15" — ~1000 lines later. The reference is correct but the distance is extreme for an appendix the reader is already deep in.

---

## Summary

| Severity | Count | Type |
|---|---|---|
| Critical | 1 | H.7 period/frequency inversion — formula and text say opposite asymptotics |
| Major | 4 | Undefined symbols (R_E², G), (H1) status inconsistency across tables, imprecise Lema 2 citation |
| Minor | 8 | Naming dissonances, missing caveats, duplicate tables, rhetorical overstatement |

The single **critical** finding (H.7) is the most actionable: the text claims period diverges when the paper's own formula says it converges to zero.
