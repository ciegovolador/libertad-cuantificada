# DEEP REVIEW: `manuscript/paper.md` with New Findings Integrated

**Review Date:** 2026-08-24  
**Review Mode:** SELECTIVE EXPANSION (hold baseline, cherry-pick high-leverage expansions)  
**Baseline:** Paper as of deep audit (2026-08-21) + new source findings

---

## EXECUTIVE SUMMARY

The paper's **core contribution** (a framework with two worked cases, exact proven/open map, measurable freedom) is **sound and novel**. The new findings from sources + deep audit **strengthen it substantially** by:
- Converting 3 major gaps into theorems (via two relaxation axes)
- Providing a unifying identity (`Cov_w(V,C)`) that generates stability, non-expansivity, fixed points
- Retracting a category error (rank collapse ≠ single-state recursion)
- Exposing honest limits more precisely

**Cost:** Two relaxation axes that don't solve the original softmax+additive case — but the paper *already declares this honestly* (§4.5.7). The new damped-wiring result fits the same mold.

**Verdict:** The paper becomes **stronger, simpler, and more honest** if it integrates these findings. The main work is structural (merge §4.5.7 + damped wiring, replace Obs 9, unify badge systems), not new math.

---

## SECTION 1: ARCHITECTURE REVIEW — The Framework's Load-Bearing Structure

### 1.1 The Two-Layer Claim: Does It Hold?

**Paper's claim (§2.2, §4.5, Appendix K):** Fast layer (state, attention) + slow layer (rules, weights). Two time scales, two distinct analyses.

**New finding (network-science-combinatorial-bridge.md):** The paper's §2.2 *already has* the damped wiring for the fast layer:
```python
p_{t+1} = (1-λ')p_t + λ'p'_t + η b_t^P   # self-distillation with EMA teacher
```
This is **structurally identical** to the PageRank/KM iteration that closes (H1) for the fast layer (non-expansive `b`, Brouwer + Opial). The paper treats `λ'` as "identity rigidity" (design parameter), but the new result shows: **if you set `p'_t := b(p_t)` and `η:=0`, you get exactly the damped iteration that converges globally.**

**Gap:** The paper doesn't connect these. §2.2 presents self-distillation as a separate mechanism; the new finding shows it *is* the convergence mechanism for the fast layer when wired as convex combination.

**Recommendation:** Merge §2.2 self-distillation with §4.5.7/damped-wiring as **two views of the same relaxation axis** (wiring). This unifies the paper's two "design parameters" (`λ', μ'`) with the mathematical relaxation that closes gaps.

---

### 1.2 The Three Regimes Table (§4.5, Appendix K.7) — Is It Complete?

**Paper's three regimes that close (H1) for softmax attention:**
1. Linearized kernel (unconditional, reduces to LQ solved in Prop 9)
2. Damped wiring (conditional on T ≥ ‖W_q‖‖W_k‖‖W_v‖R_E²)
3. Satiated branch (conditional on 0<η<η* + geometric hypotheses)

**New findings:**
- **Regime 2 (damped wiring)** is now **derived from the paper's own Appendix C** (Fluctuation-Dissipation identity), not imported. Two independent derivations (covariance route + direct softmax Jacobian) give the same bound. Coq-verified for N=2 (`AttentionNonExpansive.v`).
- **Regime 3 (satiated)** is extended to a **genuinely monotone non-gradient open neighborhood** (Obs 11bis, Appendix K.13) — not just the exact gradient line.
- **Free field (V not tied to C)**: (H1) remains **open and false in an open ball** (Obs 8, 9) — not just at a point.

**Missing from paper's regime table:** The **damped wiring regime** (now fully derived) should be listed alongside the three. Currently it's buried in sources, not in the main regime taxonomy.

**Recommendation:** Add a fourth row to the regime table in §4.5/Appendix K: "Damped wiring (convex combination)" with exact condition `T ≥ ‖W_q‖‖W_k‖‖W_v‖R_E²`, mechanism = Opial 1967 on non-expansive `b`, closes (H1) existence + convergence for fast layer, **does not require W_v=W_k**.

---

### 1.3 The Two Relaxation Axes — Are They Properly Framed?

**Current paper (§4.5.7):** "Linearized Regime: Linear Attention + Quadratic Free Energy" — relaxes *core* (softmax → linear), keeps *wiring* (additive).

**New finding (network-science-combinatorial-bridge.md):** Second axis: relax *wiring* (additive → damped/KM), keeps *core* (softmax intact).

**Key insight:** These are **orthogonal, independent relaxations**. Each closes all Theorem 1 gaps for its regime. The paper has both but treats them as separate appendices (§4.5.7 vs sources).

**Structural problem:** The paper's main text only shows Axis 1 (§4.5.7). Axis 2 lives only in sources. The "two axes" framing is the **deep generalization** the paper promises but doesn't deliver in the main text.

**Recommendation:** Create a unified **"Two Relaxation Axes" section** (new §4.5.x) with a single table:

| Axis | Relaxes | Keeps | Closes | Cost |
|------|---------|-------|--------|------|
| Core | Softmax → Linear attention | Additive wiring | H1, H4, constant-step, S_J≻0, Prop 8 exact | Loses probabilistic contemporaneity (softmax Z) |
| Wiring | Additive → Damped (convex combo) | Softmax core | H1 (existence+convergence) for fast layer | Loses "step toward equilibrium" reading; gains Brouwer+Opial |

This is the **strongest structural improvement** — it makes the paper's "proven vs open map" genuinely two-dimensional.

---

## SECTION 2: MATHEMATICAL COHERENCE — Load-Bearing Identities

### 2.1 The Unifying Identity: `Cov_w(V,C)` (Fluctuation-Dissipation)

**Paper's Appendix C:** `D_p b = (1/T) Cov_w(V,C) · W_q` — derived, used for local stability (Obs 9, R=2).

**New finding (umbral-rapido-lento-covarianza-negativa-n-general.md):** **This identity generalizes Obs 9 to any R:**
- Local stability of fixed point: `Cov_w*(V,C) < 0` (with explicit η bound: `η < -2T/Cov`)
- Verified in Coq (`FluctuationDissipation.v`, theorem `local_stability_from_negative_covariance`)
- Cross-checked against independent `AttentionFixedPointMultiplicityN3.v` (R=3, quotient rule) — same verdict

**New finding (network-science-combinatorial-bridge.md):** **Same identity gives global non-expansivity:**
```
‖∂b/∂p‖_op ≤ (1/T) ‖W_q‖ ‖W_k‖ ‖W_v‖ R_E² =: L(θ,T)
```
- Brouwer fixed point existence: **unconditional** (b: conv{V_i} → conv{V_i} always)
- Opial convergence: **conditional only on T** (free scalar, always satisfiable)
- Two independent derivations match (covariance route + Gao & Pavel 2017 softmax Jacobian bound)

**This is the paper's deepest unification:** One identity (Appendix C) generates:
1. Local stability criterion (generalizes Obs 9 to any R)
2. Global non-expansivity bound (enables damped wiring convergence)
3. Unconditional fixed point existence (Brouwer on convex hull of V_i)
4. Fluctuation-dissipation interpretation (Appendix C, predictive coding route)

**Paper's current state:** These are scattered (Obs 9 in §4.5, non-expansivity in sources, Brouwer in sources). The paper *claims* unification ("la identidad de fluctuación-disipación ya probada para R general... ya contiene la respuesta") but doesn't *show* it in the main text.

**Recommendation:** Make `Cov_w(V,C)` the **central object** of §4. Replace Obs 9 with the general criterion. Show the derivation chain: FD identity → local stability → non-expansivity → Brouwer → Opial → damped wiring convergence. This is a **single narrative thread** replacing multiple disconnected observations.

---

### 2.2 The Bivector in Discrete Time — A Genuine Surprise

**Paper's Appendix L (Prop 13):** "The bivector never destabilizes alone, sometimes stabilizes" — proven for **continuous time** (Routh-Hurwitz, slow rule game ODE).

**New finding (bivector-fast-layer-discrete-stability.md):** **In discrete time (fast layer map), the bivector CAN destabilize.**
- Schur-Cohn criterion has ceiling on |det|: `|det| < 1`
- Antisymmetric part adds `α²` to det → can push |det| over 1
- Creates spiral instability (complex conjugate eigenvalues with |λ|>1) that didn't exist at α=0
- Continuous time has no ceiling on det → bivector only helps

**This is a genuine regime-dependent reversal.** Same algebraic object (2×2 symmetric+antisymmetric), opposite conclusion.

**Paper's current state:** Appendix L proves continuous-time result. The discrete-time counterpart is in sources only. The paper doesn't contrast them.

**Recommendation:** Add a **sharp contrast box** in Appendix L (or §4.3 where discrete stability is discussed): "Continuous vs Discrete: The Bivector's Double Life." Show the same algebra, two criteria (Routh-Hurwitz vs Schur-Cohn), opposite conclusions. This is exactly the kind of "exact boundary between proven and open" the paper promises.

---

### 2.3 Linear Attention + Quadratic ℱ — Theorem 1 Unconditional

**Source (linear-attention-quadratic-free-energy.md):** Complete formalization in `LinearAttention.v` (jsCoq verified).

**What changes in Theorem 1:**

| Component | Softmax (Paper) | Linear Attention (Formalization) |
|-----------|-----------------|----------------------------------|
| Fast map F(x;θ) | Nonlinear (softmax) | **Linear in lifted feature space** |
| Free energy ℱ | −ln Z (log-sum-exp) | **Quadratic** = ½‖φ(Q)−target‖² |
| Hessian ∇²ℱ | State-dependent | **Constant** (exact, no "frozen" approximation) |
| Slow ODE | θ̇ = −ḡ(θ) (pseudo-grad) | **θ̇ = −H θ** (constant H ≽ 0) |
| Borkar (Fact 5) | Imported, unverified for softmax | **Linear SA theorem** (standard, no hypothesis) |
| H1 | Assumed | **Theorem**: ρ(A) < 1 checkable |
| H4 | Assumed | **Theorem**: linear system ⇒ bounded |
| Constant-step tracking | Gap O(η+η_s/η) declared | **Theorem**: standard linear SA |
| S_J ≻ 0 | Conjecture | **Checkable**: tr(S_J)>0 ∧ det(S_J)>0 (2×2 Routh-Hurwitz) |
| Prop 8 | "Instance worked example" | **Exact**: J = Hessian of quadratic ℱ |

**Paper's current state:** §4.5.7 presents this as "Linearized Regime" in appendix style. The table above is in sources only. The Coq formalization exists and compiles.

**Gap:** The paper frames this as "an alternative instance" but doesn't emphasize: **this is the ONLY regime where Theorem 1 is fully unconditional.** All hypotheses become checkable conditions or standard theorems.

**Recommendation:** Promote this to main text as **"Theorem 1' (Linearized Regime)"** with the table. Keep softmax in main paper as "nonlinear regime — gaps remain open." The contrast is the point.

---

## SECTION 3: ERROR & RESCUE MAP — Honest Scope of Each Result

### 3.1 What Each Result Actually Proves (vs Claims)

| Result | Paper Claims | Actually Proven (Post-Audit) | Gap |
|--------|--------------|------------------------------|-----|
| Obs 9 (R=2 stability) | "Existence and local stability resolved completely" | Local stability only; existence separate condition | Global (H1) not closed |
| Cov_w(V,C)<0 (general R) | Not in paper | Local stability of existing fixed point | Existence, uniqueness, global not closed |
| Damped wiring (H1 fast layer) | Not in paper | Existence (Brouwer, unconditional) + Convergence (Opial, T large) | Only for damped wiring, not additive |
| Linear attention regime | "Instance worked example" | Theorem 1 unconditional; all gaps become theorems | Different architecture (Performer) |
| Prop 13 (bivector never destabilizes) | Continuous time (slow game) | **False in discrete time** (fast layer) | Paper doesn't flag regime difference |
| Rank collapse motivation | "Why paper needs residual" | **Retracted** — category error (multi-token vs single-state) | Paper still uses this motivation |

**Deep audit findings (M1-M20):** 6 HIGH, 13 MEDIUM, 11 LOW items — most fixed in post-audit round. Remaining:
- M20: Prop 13(iv) unmechanized and unflagged in prose (OPEN)
- R1/R2: Fixed during verification

**Recommendation:** Add a **"What Each Result Actually Proves" table** in §5 (Scope, Limitations) or Appendix. This is the paper's promised "exact boundary between proven and open" — make it a first-class object, not scattered caveats.

---

### 3.2 The (H1) Status — Honest Accounting

**Paper's (H1) definition (§4.5, line ~599):** Global asymptotic stability + uniqueness + ρ<1 for fast layer.

**Current status (post-audit + sources):**
- **Additive recursion (Def 1)**: **Unstable** in worked example (Coq `HopfieldResidualInstability.v`), not closed generally
- **Damped wiring**: **Closed** for existence (Brouwer, unconditional) + convergence (Opial, T large) — derived from paper's own FD identity
- **Linear attention**: **Closed** (Theorem 1 unconditional)
- **Satiated branch**: **Closed** (monotone operators, conditional on η, geometric hypotheses)
- **Free field**: **Open AND false in open ball** (Obs 8, 9) — not just a point

**Paper's current framing:** "Three regimes close (H1), free field remains open." Missing: the damped wiring regime (now fully derived), and the honest statement that **additive recursion (the paper's actual Def 1) is the one that's unstable**.

**Recommendation:** Reframe (H1) status as a **2×2 table**:

| Wiring \ Core | Softmax (nonlinear) | Linear (linearized) |
|---------------|---------------------|---------------------|
| **Additive** (Def 1) | Unstable (worked example); open generally | Not applicable (different core) |
| **Damped** (convex combo) | **Closed** (existence unconditional, convergence T-large) | Closed (trivial, linear) |
| **Linear attention** | N/A | **Closed** (Theorem 1 unconditional) |

This makes the "proven vs open" map **exactly what the paper promises**.

---

## SECTION 4: TEST REVIEW — Coq Verification Coverage

### 4.1 Current Verification Table vs Paper Claims (Deep Audit M4, M5, M18, M20)

**Deep audit found:** §6.4 (Coq verification table) contradicts `sources/coq-verification-table.md` on:
- Props 16-17: Paper says ⊢, table says ∅
- Obs coverage described backwards (paper says Obs 6 mechanized half is spectral; table shows opposite)
- Half-edited spliced sentence in §6.4
- Prop 13(iv) unmechanized and unflagged
- §VIII violations: .v paths, inline lemma names, build narration in finished prose

**Post-audit status:** Most fixed (M4, M5, M6, M18). R1 resolved (Obs 9 mechanized but table keyed by filename). M20 (Prop 13(iv)) still OPEN.

**Recommendation:** 
1. Reconcile §6.4 ↔ verification table **wholesale** (one sitting)
2. Add explicit "no aplica" row for Obs 1 (definitional unpacking)
3. Flag Prop 13(iv) in prose with ◐ badge
4. Remove all .v paths from §6.4 (delegate to table per STYLE_GUIDE §VIII)

---

### 4.2 Missing Coq Coverage for New Results

| New Result | Coq Status | Needed |
|------------|------------|--------|
| `Cov_w(V,C)<0` general R | `FluctuationDissipation.v` ✓ (theorem `local_stability_from_negative_covariance`) | Already done |
| Non-expansivity bound | `AttentionNonExpansive.v` ✓ (N=2 case) | General d, R |
| Damped wiring convergence (Opial) | Not formalized | New file |
| Linear attention regime | `LinearAttention.v` ✓ | Already done |
| Bivector discrete (Schur-Cohn) | `BivectorDiscreteSchurCohn.v` ✓ (generic 2×2) | Instance with Def 7 params |
| Prop 13(iv) | Not mechanized | Open |

**Recommendation:** Prioritize damped wiring Opial formalization (closes fast layer H1 for damped case) and Prop 13(iv) (completes bivector chain).

---

## SECTION 5: DESIGN & UX — The Reader's Journey

### 5.1 The "Two Freedoms" Partition — Is It Clear?

**Paper's central partition:** S/C = (V·N)/C → freedom-of-goal (acts on C) vs freedom-of-continuation (persists in S).

**Current state:** Introduced in §2.1, table in §4, revisited in §4.4. The partition is the paper's spine.

**Issue:** The two relaxation axes (core vs wiring) map to this partition:
- **Core relaxation** (linear attention) → changes S (subjectivity/rule)
- **Wiring relaxation** (damped) → changes how C (conditions) are approached

But this mapping is **never made explicit**. The reader sees two separate technical relaxations, not a unified design.

**Recommendation:** In the "Two Relaxation Axes" section, add a row mapping each axis to S/C:
| Axis | Relaxes | S/C Side | Active Inference Route |
|------|---------|----------|------------------------|
| Core | S (rule) | Numerator S=V·N | Perception (change self) |
| Wiring | C (approach) | Denominator C | Action (change world) |

This makes the partition **generative** — it predicts where relaxations live.

---

### 5.2 Badge Systems — Dual Epistemic Confusion (Deep Audit M17)

**Two badge systems in paper:**
1. **Appendix E (tabla periódica)**: ⊢ demostrado / ~ / ≈ / ∅ vacío / — imposible
2. **§6.4 (Coq table)**: ⊢ mecanizado / ◐ / ∅ no formalizado

**Same glyphs (⊢, ∅), different meanings.** ◐ appears twice with no legend anywhere.

**Deep audit fix:** §6.4 now opens with cross-axis warning + full legend. But Appendix E still uses its own system.

**Recommendation:** **Unify to one system** (the §6.4 one is more precise). Add the legend to Appendix E. Remove the dual system entirely — it "directly strains the Resumen's promise 'trazada sin ambigüedad'."

---

### 5.3 Notation Drift — Triple/Quadruple Duty (Deep Audit LOW)

**Worst offenders (per audit):**
- `m`: rule dim / m vecindarios / proof index (Appendix L)
- `e₂`: Clifford basis element / elementary symmetric function (same appendix)
- `T`: temperature / horizon [0,T] / Euler map name / T* thresholds (K.14, Prop 15)
- `κ`: decay rate (two places) / absent from Appendix A disambiguation
- `Λ`: Lyapunov exponent / exterior power Λ²
- `ρ`: spectral radius / generic metric (Prop 16) ~15 lines from ρ_tab
- `V(t)`: Lyapunov function vs virtues V_i

**Recommendation:** One notation cleanup pass. At minimum: disambiguation table in Appendix A (currently missing κ, Λ, ρ). This is low effort, high reader value.

---

## SECTION 6: SPECIFIC EDIT PROPOSALS (Prioritized)

### P0 — Must Do (Blockers for Coherence)

| # | Edit | Location | Effort |
|---|------|----------|--------|
| 1 | Replace Obs 9 with `Cov_w(V,C)<0` general criterion | §4.5, Appendix K.13 | Low (source exists, Coq done) |
| 2 | Add damped wiring as 4th regime in (H1) taxonomy | §4.5, Appendix K.7 | Low (source exists, Coq N=2 done) |
| 3 | Create unified "Two Relaxation Axes" section with table | New §4.5.x | Medium (merge §4.5.7 + sources) |
| 4 | Reconcile §6.4 ↔ verification table wholesale | §6.4, sources/coq-verification-table.md | Medium (one sitting) |
| 5 | Unify badge systems (⊢/◐/∅ legend everywhere) | Appendix E, §6.4 | Low |
| 6 | Flag Prop 13(iv) as ◐ in prose | Appendix L | Trivial |

---

### P1 — High Leverage (Strengthens Framework)

| # | Edit | Location | Effort |
|---|------|----------|--------|
| 7 | Promote Linear Attention regime to "Theorem 1'" with table | §4.5.x (new) | Medium (source table exists) |
| 8 | Show `Cov_w(V,C)` as generator: FD → stability → non-expansivity → Brouwer → Opial | §4 (new narrative thread) | Medium (derivations exist) |
| 9 | Add Continuous vs Discrete bivector contrast box | Appendix L / §4.3 | Low (derivation in source) |
| 10 | Retract rank-collapse motivation for residual | §2.3, §4.5.7, sources | Low (source has corrected framing) |
| 11 | Add "What Each Result Actually Proves" table | §5 or Appendix | Low (content from audit) |

---

### P2 — Polish (Reader Experience)

| # | Edit | Location | Effort |
|---|------|----------|--------|
| 12 | Notation disambiguation table (κ, Λ, ρ, T, m, e₂) | Appendix A | Low |
| 13 | Fix Zeno row quantifier ("serie discreta suma finito, EDO nunca llega a cero") | §3.1 table | Trivial (audit fixed) |
| 14 | Fix α∈(0,1] vs α∈(0,1) endpoint inconsistency | Appendix K.3 | Trivial (audit fixed) |
| 15 | Fix W_q chain-rule factor in Obs 7/9 threshold | Appendix K.10/K.13 | Low (audit fixed) |
| 16 | Fix duplicated Prop 3 citation in Appendix B | Appendix B | Trivial (renumber fixed) |
| 17 | Fix Γ double-booking disambiguation | Appendix A | Low (audit fixed) |
| 18 | Fix Obs 12 "Proposición 9(ii)" → Prop 14(ii) | Appendix K | Trivial (renumber fixed) |

---

## SECTION 7: STRATEGIC QUESTIONS (Require User Decisions)

### D1 — Scope: How Far to Push the "Two Axes" Unification?

**ELI10:** The paper has two independent ways to close Theorem 1's gaps: (1) change the attention core to linear, (2) change the wiring to damped. Both are in sources but only (1) is in the main paper. The "two axes" framing is the deep generalization — it shows the framework generates its own relaxation space.

**Stakes if wrong:** If we don't unify, the paper reads as "here's a framework with some appendix relaxations." If we do, it reads as "here's a framework that generates a 2D space of tractable regimes, with the original case at the hard corner."

**Recommendation:** **Full unification** (P0 #3 + P1 #7 + P1 #8). This is the paper's strongest possible form — it turns "gaps" into "a map of regimes."

**Completeness:** 9/10 (covers all gaps, both axes, honest costs)

**Options:**
- A) Full unification: new §4.5.x "Two Relaxation Axes" with table, `Cov_w` narrative thread, Theorem 1' promoted (recommended)
- B) Partial: keep §4.5.7 as-is, add damped wiring as separate appendix subsection
- C) Minimal: only fix errors (P0), no structural unification

**Net:** A trades ~2 days human / 30 min CC for a paper that *demonstrates* its own framework's generativity. B/C leave the unification implicit in sources.

---

### D2 — Honesty: How Explicit About Additive Recursion's Instability?

**ELI10:** The paper's Definition 1 uses additive wiring (`p_{t+1} = p_t + ηb_t`). This is proven unstable in the worked example (Coq). The damped wiring that *does* converge is a different recursion. The paper currently frames damped wiring as "a relaxation" but doesn't say "the actual Definition 1 recursion is the unstable one."

**Stakes if wrong:** Reader thinks the framework's main recursion is stable; it's not. The paper's honesty promise ("frontera entre lo demostrado y lo abierto trazada sin ambigüedad") requires stating this clearly.

**Recommendation:** **Explicit 2×2 table in §5** (P1 #11) showing additive+softmax = unstable/open. This is non-negotiable for the paper's stated standard.

**Completeness:** 10/10 (meets paper's own promise)

**Options:**
- A) Explicit 2×2 table in §5: "Additive+Softmax = unstable; Damped+Softmax = closed; Linear+Additive = closed" (recommended)
- B) Stronger caveat in §4.5.7 and Def 1 discussion
- C) Current state (implicit in sources only)

**Net:** A is the only option consistent with "trazada sin ambigüedad."

---

### D3 — Coq Coverage: Formalize Damped Wiring Opial Proof?

**ELI10:** The damped wiring convergence (Opial 1967 on non-expansive b) is now a **derived theorem** from the paper's own FD identity. It closes (H1) for the fast layer. But it's not mechanized in Coq yet.

**Stakes if wrong:** The paper's verification table (§6.4) will show this as ◐ or ∅, weakening the "proven vs open" map for a result that's now central.

**Recommendation:** **Yes, formalize it.** It's a clean Coq project: non-expansive map on Hilbert space, Opial's theorem, finite dimension → strong convergence. `AttentionNonExpansive.v` already has N=2 non-expansivity. Need general d,R + Opial.

**Completeness:** 8/10 (general d,R needs work; N=2 done)

**Options:**
- A) Formalize general d,R damped wiring convergence in Coq (recommended — closes verification gap for a main result)
- B) Mark as ◐ in verification table with "Opial proof standard, mechanization pending"
- C) Don't formalize; keep in sources only

**Net:** A costs ~1-2 days human / 1 hour CC but makes the verification table honest for a headline result. B is acceptable if Coq time is constrained.

---

### D4 — Notation Cleanup: One Pass or Scoped?

**ELI10:** The paper has 7+ symbols with triple/quadruple duty. The deep audit flagged this as LOW but pervasive. Fixing all at once risks introducing errors; fixing piecemeal leaves inconsistencies.

**Stakes if wrong:** Reader confusion in Appendix L (worst) and K.14. Lowers trust in precision.

**Recommendation:** **One focused pass** on Appendix L (worst: m, e₂, T, κ, Λ, ρ, V all overloaded) + Appendix A disambiguation table update. Other appendices: fix only where audit flagged (K.14 T, K.3 T*, Prop 15 T*).

**Completeness:** 7/10 (targets worst offenders)

**Options:**
- A) Full notation audit + disambiguation table (recommended for Appendix L + A)
- B) Only audit-flagged fixes (P2 items)
- C) Defer to next revision

**Net:** A is low effort (grep + replace) for high reader value in the densest appendix.

---

## SECTION 8: CEO REVIEW SUMMARY

**Mode Selected:** SELECTIVE EXPANSION (hold baseline, cherry-pick high-leverage expansions)

**Strongest Challenges Found:**
1. **The framework generates two relaxation axes** (core + wiring) but only shows one in main text — the unification is the paper's deepest generalization
2. **`Cov_w(V,C)` is the unifying generator** for stability, non-expansivity, fixed points, FD — currently scattered across Obs 9, sources, appendices
3. **Additive+Softmax (Def 1) is unstable** — the paper's honesty promise requires stating this explicitly in the proven/open map
4. **Badge systems conflict** (⊢/∅ mean different things in Appendix E vs §6.4) — violates "sin ambigüedad"
5. **Prop 13(iv) unflagged** in prose but ◐ in table — inconsistency in the verification map

**Recommended Path:**
1. Execute P0 edits (6 items) — fixes coherence, honesty, verification
2. Execute P1 edits (5 items) — delivers the "two axes" unification that makes the framework generative
3. Decide D3 (Coq formalization of damped wiring) based on Coq bandwidth
4. Execute P2 edits (notation cleanup) — low effort, high trust

**Accepted Scope (In):**
- All P0 + P1 edits
- D1: Full unification (new §4.5.x "Two Relaxation Axes")
- D2: Explicit 2×2 instability table in §5
- D4: Appendix L + A notation cleanup

**Deferred (Out with Reason):**
- Full Coq formalization of general d,R damped wiring (D3-B) — if Coq bandwidth constrained, mark ◐ with note
- Global nonlinear dynamics at m≥3 (chaos) — genuinely open, paper already declares this
- Bisimulation at T>0 for unbounded board — paper already declares open (Props 17/18 only bounded)

**NOT in Scope:**
- Solving (H1) for free softmax field — paper correctly declares open + false in open ball
- Changing Def 1 to damped wiring — would change the framework's core object; the relaxation axes *are* the framework's answer
- New mathematical theorems — the contribution is the framework, not the math

---

## NEXT STEPS

1. **Confirm mode & scope** (D1-D4 decisions above)
2. **Execute P0 edits** in single coherent commit (they're independent, localized)
3. **Draft new §4.5.x "Two Relaxation Axes"** merging §4.5.7 + damped wiring source
4. **Rewrite §4.5/§5 (H1) status** with 2×2 table + `Cov_w` narrative thread
5. **Reconcile §6.4 ↔ verification table** (one sitting)
6. **Notation cleanup pass** (Appendix L + A)
7. **Coq formalization decision** (D3) → execute or mark ◐
8. **Rebuild paper.html, extend Coq web bundle** (repo hygiene from deep audit Part I)

---

*Review complete. Ready for implementation decisions on D1-D4.*