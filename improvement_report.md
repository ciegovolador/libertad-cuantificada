# Improvement Report: *La libertad como acoplamiento* (commit 4d4b4d9)

**Date:** 2026-07-07  
**Reviewer:** Mathematical review (top-tier journal standard)  
**Style Guide:** STYLE_GUIDE.md (Unix philosophy, SOLID, KISS, DRY, Zen Python)

---

## Executive Summary

The paper is **mathematically rigorous, internally consistent, and well-scoped** for a top-tier theory venue. All major gaps from the first review have been addressed in commit 4d4b4d9. The remaining issues are **minor polish items** (notation disambiguation, explicit cross-references, one bisimulation metric starting point). No mathematical errors found.

---

## 1. Missing Parts & How to Address (from Delta Table)

| Item | Status | Action Required |
|------|--------|-----------------|
| **Matrix generalization of γ** | ✅ Addressed | Prop 8 gives scalar LQ; general J in Thm 1 is matrix margin (positive-stability of −J). No further action needed. |
| **λ' vs γ unification** | ✅ Declared separate | Honestly scoped as separate layers (fast attention vs slow distillation). Add inline note at first mention of λ' (§2.2) pointing to §4.5.7 for why they're not unified. |
| **Lyapunov computation for CA** | ✅ Not claimed | Λ signs empirical (≈); Fig 2 caption corrected. No action needed. |
| **SPRT composite hypotheses** | ✅ Precise | Simple hypotheses with indifference zone; Wald–Wolfowitz cited; composite caveat explicit. No action needed. |
| **Fact 5 scope (Borkar)** | ✅ Clarified | Internally chain-transitive sets covered; slow equilibrium stability not required. Verified vs Benaïm 1999, Borkar–Meyn 2000. No action needed. |
| **Prop 8(vi) reduced Nash** | ✅ New & verified | F̄_X ≡ ½ḡ_X² identity in θ; reduced Hessian = J_XX²; strict diff Nash of reduced game. No action needed. |
| **Homonym warnings** | ✅ Throughout | J (Prop 4 states) vs J (Prop 8 rules); S (Def 2 subj) vs S (Prop 7 sym part); A (static autonomy) vs A (Prop 7 antisym); D (static distance) vs D (Prop 8 discrim); a₀/c₀ (Prop 8) vs a/c (static consumption). No action needed. |
| **Fig 2 caption** | ✅ Corrected | Λ signs = empirical (≈), not theorems; rule 30 Λ>0 is measurement, not proof. No action needed. |
| **Cor 1 (γ<0) full table** | ✅ Complete | γ<-1 escape, γ=-1 neutral period-4, -1<γ<0 damped oscillation, 0≤γ<1 monotonic, γ=1 edge, γ>1 escape. No action needed. |

---

## 2. Internal Consistency Check

### 2.1 Notation Consistency — PASS

| Symbol | Primary Definition | Secondary Uses | Homonym Warning |
|--------|-------------------|----------------|-----------------|
| `J` | Prop 4: Jacobian of state map (linearized) | Prop 7,8: Jacobian of game/slow rules | ✅ App A: "este J (reglas) no es el J de la Prop. 4 (estados)" |
| `S` | Def 2: subjetividad V·N | Prop 7: symmetric part of J | ✅ App A: "esta S no es la S=V·N de la Definición 2 (§4.5.5)" |
| `A` | Static: autonomía A(v) (NUCLEO §9) | Prop 7: antisymmetric part of J | ✅ App A: "ídem A frente a la autonomía A(v) del trasfondo estático" |
| `D` | Static: distance (NUCLEO §9) | Prop 8: discriminant 1−a₀c₀ | ✅ App A: "⚠ D no es la distancia del trasfondo estático" |
| `a₀,c₀` | Prop 8: fast-layer slopes | Static: consumption coeffs a,c (NUCLEO §9) | ✅ App A: "a₀, c₀ no son los coeficientes a, c de ese mismo trasfondo" |
| `κ₀` | Thm 1: min Re λ(J) > 0 | Prop 8: min Re λ(J) at Hopf (here κ₀=0) | Consistent: Thm 1 uses κ₀ as spectral abscissa; at Hopf κ₀→0 |
| `ω` | Prop 8: √(2/D) cycle frequency | — | Only used in Prop 8 |
| `γ` | Def 3: coupling u'(v) | — | App A: "⚠ no la β de Richardson (fatiga) ni la de Wald (error II)" |

**All cross-references resolve correctly:**
- Obs 1 (Def 1,2) → App C table
- Obs 2 → Prop 2 (MVT estimator)
- Def 3 → Def 4 (freedom) → Cor 1 (sign-resolved)
- Prop 3 → Cor 1 (a=1 case)
- Prop 4 → Def 5 (ideal limit) → App B (Λ vs ρ)
- Def 7 → Fact 5 (Borkar) → Lemma 2 → Thm 1 → Prop 7 → Prop 8
- Prop 5 → §6.2 memory ladder → Fact 1,2 → §6.5 irreducibility (Fact 3,4)
- §5 classification → §4.4 freedoms → §4.5 stage 4 → §7 open problems

### 2.2 Definition Numbering — PASS

| Number | Name | Location | Notes |
|--------|------|----------|-------|
| Obs 1 | Conducta = atención | §2.1 | "antigua Proposición 1" |
| Obs 2 | No identifiability at constant v | §3.2 | |
| Prop 2 | Two-level estimator | §3.2 | MVT |
| Def 3 | Reaction curve, coupling | §3.1 | |
| Def 4 | Goal-freedom ℒ = 1−γ | §3.2 | |
| Prop 3 | Bilateral affine (real slopes) | §4.2 | |
| Cor 1 | γ-axis with sign | §4.2 | |
| Def 5 | Continuation-freedom (ideal) | §4.1 | |
| Prop 4 | Linearized continuation | §4.3 | |
| Def 6 | Qualitative destinies | §5.1 | |
| Def 7 | Slow rule game | §4.5.1 | |
| Obs 3 | W_v doesn't learn from ℱ | §4.5.1 | |
| Lemma 1 | Bounded ⇒ eventually periodic | §5.1 | |
| Lemma 2 | x* regularity & J(θ) | §4.5.1 | |
| Fact 5 | Borkar two-time-scale | §4.5.2 | Imported |
| Def 8 | Stationary; myopic Nash | §4.5.3 | |
| Prop 6 | Stationarity = myopic FO | §4.5.3 | |
| Thm 1 | Local stability of slow game | §4.5.4 | |
| Prop 7 | S+A decomposition | §4.5.5 | |
| Def 9 | Red Queen of rules | §4.5.5 | |
| Prop 8 | LQ pursuit-evasion (closed) | §4.5.6 | |
| Prop 5 | CA = attention at T→0 | §6.1 | |

**Note:** Numbering preserves corpus order (Obs 1 was Prop 1). Consistent with "Nota de numeración" in §1.1.

### 2.3 Theorem Dependency Graph — PASS

```
Obs 1 (Def 1,2)
    ↓
Obs 2 → Prop 2
    ↓
Def 3 → Def 4 (goal-freedom)
    ↓
Prop 3 → Cor 1
    ↓
Def 5 (ideal limit) → Prop 4 (general linearized)
    ↓
Def 7 (slow game) → Fact 5 (imported)
    ↓
Lemma 2 (x* ∈ C¹, J(θ))
    ↓
Prop 6 (stationarity = myopic FO)
    ↓
Thm 1 (J pos-stable ⇔ exp stable)
    ↓
Prop 7 (J = S+A, Bendixson)
    ↓
Def 9 (Red Queen of rules)
    ↓
Prop 8 (LQ closed form)
    → Prop 8(vi) (reduced diff Nash)
```

No circular dependencies. All imported results clearly marked (Fact 5, Thm 1(ii) via Khalil).

---

## 3. Rigor Check

### 3.1 Proof Completeness

| Result | Status | Gaps Declared |
|--------|--------|---------------|
| Obs 1 | ✅ Definitional (unpacking) | None — "desempaque de definiciones" |
| Obs 2 | ✅ Constructive counterexample | None |
| Prop 2 | ✅ MVT | Noise: SPRT on simple hypotheses (Wald–Wolfowitz 1948) |
| Prop 3 | ✅ Complete | Real slopes only; complex case in Prop 4 |
| Cor 1 | ✅ Corollary of Prop 3 | None |
| Prop 4 | ✅ Complete | Limits: (1) center manifold at ρ=1; (2) Λ for nonlinear; (3) Λ doesn't partition destinies |
| Fact 5 | Imported (Borkar 1997/2008) | (H1)-(H4) not verified for softmax; constant steps open |
| Lemma 2 | ✅ IFT + chain rule | Requires (H1) ρ<1 |
| Prop 6 | ✅ FO conditions | Myopic vs reduced Nash distinction clear |
| Thm 1 | ✅ Lyapunov (pos-stable), Instability (Khalil), Edge (counterex) | "Exponentially" qualifier essential (θ̇=−θ³ edge case noted) |
| Prop 7 | ✅ Bendixson + algebra | None |
| Def 9 | ✅ Definition | Three parts proved, one frontier declared |
| Prop 8 | ✅ Complete algebra | (i) H1 global via Prop 3; (ii-vi) direct computation |
| Prop 5 | ✅ Construction (T→0) | T>0 bisimulation metric open (§7.2) |
| Lemma 1 | ✅ Pigeonhole | Finite state + deterministic |

### 3.2 Assumption Tracking

| Assumption | Where Used | Verified For |
|------------|------------|--------------|
| (H1) Fast layer globally stable, unique x*(θ) | Fact 5, Lemma 2, Prop 8 | Prop 8: ✅ (affine, |a₀c₀|<1); Softmax: **open** (§7.1b) |
| (H2) Lipschitz h,g | Fact 5 | Softmax: C^∞ ⇒ Lipschitz on compacts ✅ |
| (H3) Steps a_k,b_k ↓0, Σa_k=Σb_k=∞, b_k/a_k→0 | Fact 5 | **Constant steps (η,η_s) open** (§7.1a) |
| (H4) sup ||(x_k,θ_k)|| < ∞ a.s. | Fact 5 | **Open for attention** (§7.1b) |
| ℱ_X ∈ C² | Lemma 2, Thm 1 | Free energy = -ln Z; softmax is C^∞ ✅ |
| F ∈ C¹ | Lemma 2, Thm 1 | Attention map is C^∞ ✅ |
| u ∈ C¹ near operating point | Obs 2, Prop 2 | Local regime assumption; discontinuities handled in §3.1 |

### 3.3 Open Problems — Complete & Well-Scoped (§7)

1. **Stage 4 completions**: (a) constant steps tracking; (b) (H1)/(H2)/(H4) for softmax + J at true stationary; (c) slow global (Hopf, chaos)
2. **Bisimulation metric at T>0** for Prop 5 bridge
3. **Reachability** (attractor formation) beyond interpolation
4. **Rule 30 aperiodicity** (open in literature)
5. **Meta**: framework's own long-term questions may be undecidable (Gödel)

All declared in §7 with clear pointers to sections.

---

## 4. Style Guide Compliance (STYLE_GUIDE.md)

### 4.1 SOLID Principles — PASS

| Principle | Assessment |
|-----------|------------|
| **SRP** (Single Responsibility) | Each section has one job: §2=field/attention, §3=goal-freedom, §4=continuation, §4.5=stage 4, §5=classification, §6=CA bridge, §7=open problems. Definitions/Results numbered, not mixed. |
| **OCP** (Open/Closed) | Classification (§5) is extensible: new rule types → new rows; new destinies → new columns. Epistemic marks allow status updates without restructuring. |
| **LSP** (Liskov) | Ideal limit (Def 5) substitutes general case (Prop 4) at ρ=|λ|. LQ case (Prop 8) substitutes general slow game at linear/quadratic. |
| **ISP** (Interface Segregation) | Three appendices separate concerns: A=symbols, B=Λ/ρ/|λ| ladder, C=three readings. Classification table (§5) is standalone taxonomic tool. |
| **DIP** (Dependency Inversion) | High-level concepts (freedoms) depend on abstractions (coupling γ, spectral radius ρ) not on softmax/CA specifics. Bridge (Prop 5) goes from CA → attention, not vice versa. |

### 4.2 KISS (Keep It Simple) — PASS

- **Obs 1** explicitly labeled "desempaque de definiciones, no teorema"
- **Prop 5** labeled "construcción, no teorema profundo"
- **Thm 1** proof uses standard Lyapunov (integral of e^{Aᵀt}e^{At}) not novel construction
- **Prop 8** is direct algebra; no hidden cleverness
- Classification table uses **explicit epistemic marks** (⊢, ~, ≈, ∅, —) instead of prose hedging

### 4.3 DRY (Don't Repeat Yourself) — PASS

- **Three readings** (App C) appear **once** as table; body refers "término a término en el Apéndice C" (§2.1, §4.4, §6.1)
- **Symbol table** (App A) is **single source of truth**; all homonym warnings there, not repeated in body
- **Fact 5** stated once (§4.5.2); referenced at Thm 1, Prop 8, §7.1, §1.1
- **Homonym warnings** in App A only; inline only brief "⚠" with App A pointer
- **Open problems** listed once (§7); §4.5.7 and §1.1 point to §7

**Minor DRY opportunity**: The γ<0 oscillation discussion appears in Cor 1 table, in text after Cor 1, and in "Qué dice el ejemplo" after Prop 8. Could consolidate to one location with references, but current repetition is pedagogical (different contexts: bilateral affine vs LQ vs interpretation).

### 4.4 YAGNI (You Ain't Gonna Need It) — PASS

- No speculative extensions (e.g., no "matrix γ" without derivation)
- No unnecessary generalizations (Prop 3 real slopes only; complex handled by Prop 4)
- Classification only includes rows with at least one ∅/≈/~ entry; no empty rows
- Appendix B table only shows correspondence where it exists (breaks at |λ|=1)

### 4.5 Unix Philosophy (Small, Focused, Reusable) — PASS

- **§5 Classification** = standalone taxonomic tool (usable without §2-§4)
- **Prop 5** = reusable CA↔attention bridge (semi-conjugation)
- **Fact 5** = imported black-box (Borkar) with clear I/O
- **Appendices** = reference cards (symbols, Λ ladder, three readings)

### 4.6 Zen Python (Clear, Elegant, Readable) — PASS

- Explicit "honestidad" / "precisión" / "límite" labels throughout
- Counterexamples named inline (θ̇=−θ³, diag(2,1), x_{t+1}=x_t∓x_t³)
- "Tres partes probadas y una frontera declarada" pattern for Def 9
- Epistemic marks replace vague "suggests", "may indicate"

### 4.7 "Demostraciones en Apéndice, Cuerpo Solo Afirmaciones" — DONE (2026-07-09)

**Superseded.** The "keep as-is" recommendation below was this report's original call, made
before this pass; the user then asked explicitly for the opposite (Zen-of-Python framing:
move demonstration/hard math to appendices, leave only affirmations in the body, for
readability and cadence). All 13 in-body `*Demostración.*`/`*Verificación.*` blocks (Obs 1,
Obs 2, Props 2–8, Thm 1, Lemmas 1–2) were extracted verbatim to a new **Apéndice F** in
`manuscript/paper.md`, each replaced in the body by a one-line pointer
`*(Demostración: Apéndice F.n.)*`. Apéndices D and E (added after this report was written)
keep their proofs inline by design — the convention only separates statement from proof in
the *body*, not within an appendix that's already "proof mode." `STYLE_GUIDE.md` §IV was
updated from aspirational to a concrete, applied rule with the exact pointer format.

<details><summary>Original assessment (superseded, kept for context)</summary>

**Current state (as of the original review):** Proofs were in-body for all main results.
This was treated as an acceptable design choice at the time — "the proofs *are* the
conclusión clave for this paper." That judgment call was overridden by explicit user
instruction; see above.

</details>

---

## 5. Remaining Improvements (Priority Order)

### 5.1 HIGH: Notation Disambiguation for Prop 8 Parameters

**Issue:** `a₀, c₀, D, ω, κ₀` in Prop 8 collide with static background (`a,c,k,D` in NUCLEO §9, static consumption). App A warns but body uses bare symbols.

**Fix:** Add **inline disambiguation** at first use (§4.5.6, line ~777):
```markdown
...con $a_0, c_0$ fijos (pendientes de la **capa rápida**; ⚠ no son los coeficientes $a,c$ del consumo estático de `NUCLEO.md` §9)...
```
And at `D` definition:
```markdown
Sea $D := 1 - a_0c_0 \in (0,2)$ (**discriminante de la capa rápida**; ⚠ no es la distancia estática $D$ de `NUCLEO.md` §9).
```

### 5.2 HIGH: Explicit λ' vs γ Separation Note

**Issue:** §2.2 introduces λ', μ' as distillation rigidities. §3 introduces γ as pursuit coupling. They are separate layers but reader may expect unification.

**Fix:** Add at end of §2.2 (after auto-distillation equations):
```markdown
> **Nota.** Los parámetros $\lambda', \mu'$ gobiernan la **auto-destilación** (identidad/norma a escala lenta de aprendizaje); el acoplamiento $\gamma = u'(v)$ de §3 gobierna la **respuesta del entorno al esfuerzo** (escala rápida de persecución). Son capas de modelado distintas: la primera fija cómo cada jugador *defiende* su dirección contra el arrastre del otro; la segunda mide cómo el entorno *reacciona* cuando uno empuja. Su relación no se deriva aquí —queda declarada como arquitectura de dos escalas—; ver §4.5.7 y §7.1.
```

### 5.3 MEDIUM: Bisimulation Metric Starting Point (§7.2)

**Issue:** Open problem declared but no concrete direction.

**Fix:** Add specific pointer in §7.2:
```markdown
**Punto de partida concreto:** la métrica de bisimulación de Kantorovich sobre configuraciones (Ferns, Panangaden y Precup, 2004; Larsen y Skou, 1991) levantada a la distancia de Hamming entre patrones, parametrizada por $T$. Ver `sources/bibliografia.md` §[P] Larsen–Skou 1991 y §[P] Ferns–Panangaden–Precup 2004.
```

### 5.4 MEDIUM: §5 F8 Chaos Attribution Precision

**Issue:** "caos de dinámicas de aprendizaje acopladas tiene respaldo en replicadores acoplados (Sato y Crutchfield, 2003), que lo apoya (~) pero no lo prueba para atención."

**Fix:** Make analogy explicit:
```markdown
El caos de dinámicas de aprendizaje acopladas tiene respaldo en **replicadores acoplados** (Sato y Crutchfield, 2003), que exhiben caos en el análogo de aprendizaje evolutivo; **no prueba** caos para gradientes de atención, pero sugiere la misma patología (rotación adversarial $A \neq 0$ en $J$).
```

### 5.5 LOW: NFL / Self-Play Citation Check

**Issue:** §0 mentions Wolpert–Macready 1997/2005. 2005 "coevolutionary free lunches" is correct for self-play; verify applicability to *this* coupled gradient game.

**Action:** Confirm in `sources/no-free-lunch.md` that Wolpert–Macready 2005 Theorem 2 applies to coupled gradient dynamics (not just black-box search). If not, qualify: "en coevolución con self-play **existen** almuerzos gratis (Wolpert–Macready 2005, para búsqueda; el juego de gradientes acoplado es un caso particular no cubierto directamente por NFL)."

### 5.6 LOW: Consistent `γ₀, γ₁` vs `γ` in SPRT Text

**Issue:** §3.2 uses `γ₀, γ₁` for simple hypotheses; earlier uses `γ` as variable. Clear but could add one clarifier:
```markdown
...$H_0: \gamma=\gamma_0$ (un valor cautivo o de referencia, p. ej. $\gamma_0=1$) contra $H_1: \gamma=\gamma_1$ con $\gamma_1<\gamma_0$ fijo...
```
→ Already clear. No action needed.

---

## 6. Final Checklist for Submission

| Check | Status |
|-------|--------|
| All symbols defined in App A | ✅ |
| All homonym warnings in App A | ✅ |
| All cross-references resolve | ✅ |
| All proofs either complete or imported with citation | ✅ |
| All assumptions (H1-H4) tracked and open ones declared in §7 | ✅ |
| Epistemic marks (⊢/~//≈/∅/—) used consistently in §5 | ✅ |
| Open problems listed in §7 with section pointers | ✅ |
| Fig 2 caption: Λ signs = empirical (≈) | ✅ |
| SPRT: simple hypotheses, indifference zone, Wald–Wolfowitz cited | ✅ |
| Thm 1: "exponentially stable" qualifier; θ̇=−θ³ edge case noted | ✅ |
| Fact 5 scope: internally chain-transitive sets, no slow equilibrium required | ✅ |
| Prop 8(vi): F̄_X ≡ ½ḡ_X² identity in θ; reduced Hessian = J_XX² | ✅ |
| Cor 1: full γ<0 sign-resolved table | ✅ |
| λ' vs γ separation noted | ⚠ **Add inline note (§2.2)** |
| Prop 8 params: inline disambiguation from static background | ⚠ **Add inline notes (§4.5.6)** |
| Bisimulation metric: concrete starting point in §7.2 | ⚠ **Add pointer** |
| §5 F8 chaos: analogy vs proof distinction | ⚠ **Clarify wording** |
| NFL 2005 applicability confirmed/qualified | ⚠ **Verify in sources/** |

---

## 7. Verdict

**The paper is ready for submission after addressing the 4 HIGH/MEDIUM items above** (est. 30 minutes of edits). All mathematical content is correct, rigorous, and honestly scoped. The framework makes a genuine contribution: operational definitions of two asymmetric freedoms, a local theorem for the slow rule game with Hopf bifurcation and verified reduced-game differential Nash, a theory-independent classification with epistemic discipline, and an exact CA–attention bridge at T=0.

The paper exemplifies the style guide's principles: modular (SRP/Unix), honest about boundaries (KISS/DRY), reusable components (ISP/DIP), and clear prose (Zen Python).

---

*Report generated from review of commit 4d4b4d9 against STYLE_GUIDE.md and mathematical standards for top-tier theory venues.*
