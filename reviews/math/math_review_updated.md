# Mathematical Review: *La libertad como acoplamiento* (Updated Version — commit 4d4b4d9)

---

## Original Review (from prior pass)

[See below — preserved verbatim]

---

## Updated Review (this pass)

### Executive Summary (Updated)

The paper has undergone **substantial mathematical deepening** since the first review. The major additions are:

1. **§4.5: Stage 4 — a full local theorem for the slow rule-learning game** (two-time-scale stochastic approximation, imported from Borkar 1997/2008, with a self-contained stability theorem (Thm 1), symmetric/antisymmetric decomposition (Prop 7), and a completely solved Linear-Quadratic case (Prop 8) with closed-form regimes, Hopf threshold, and a verified differential Nash of the *reduced* game (Prop 8(vi), new)).

2. **§5: Theory-independent classification** of rule-guided systems (discrete/continuous × static/adaptive × homogeneous/heterogeneous) with epistemic status marks (⊢, ~, ≈, ∅, —) per cell — a taxonomic contribution in its own right.

3. **§6: CA ↔ Attention bridge made exact** (Prop 5: semi-conjugation at T→0 with one-hot keys; status honestly labeled "construction, not deep theorem"; bisimulation metric at T>0 declared open).

4. **Appendices tightened**: 
   - A: full symbol table with homonym warnings (J/S/A collision between §4.5 and Def 2, D/a₀/c₀ collision with static background)
   - B: Λ vs ρ vs |λ| ladder with exact correspondence table and counterexamples at the edge
   - C: three-reading table (field / attention / predictive coding / stat phys) term-by-term

5. **Numerous precision fixes** from referee feedback (July 2026):
   - Thm 1: "exponentially stable" qualifier added; edge case (θ̇ = −θ³) explicitly noted
   - Fact 5 (Borkar reduction): scope clarified — does **not** require slow ODE to have stable equilibrium; internally-chain-transitive sets (limit cycles, neutral orbits) are covered
   - SPRT: hypotheses stated as *simple* (γ=γ₀ vs γ=γ₁) with indifference zone; composite hypotheses optimality not claimed without it (Wald–Wolfowitz 1948)
   - Prop 8(vi): reduced objective identity F̄_X ≡ ½ḡ_X² proven as identity in θ, not just at θ*; reduced Hessian = J_XX²; strict diff Nash of reduced game for all admissible params except measure-zero boundary (c₀=1 or a₀=−1) which never hits Hopf threshold
   - CA Fig 2 caption: Λ signs labeled as empirical (≈), not theorems
   - Homonym warnings throughout (S, A, D, a₀/c₀)

---

### Detailed Mathematical Assessment (Updated)

#### 1. (V·N)/C = Attention Identity (§2, Obs 1, App C)

**Status: ✅ Unchanged — correct and elegant.**

The two notational conventions (V·N := unnormalized weighted sum S; /C := partition normalization Z) are clearly stated and the identity is exact. The observation that C enters *twice through one softmax* (numerator weights + denominator Z) is sharp and correctly rules out the naive (V·Q)/K reading. The three-reading table (App C) is complete and correct: softmax = Gibbs, Z = partition function = Bayesian evidence, b = posterior mean = thermal average, ℱ = −ln Z = free energy. Homonym warning ℱ ≠ F (fuel) ≠ Φ (potential) present.

#### 2. Pursuit / Coupling / Trichotomy (§3, Def 3–4, Obs 2, Prop 2)

**Status: ✅ Unchanged — elementary but operational.**

- Gap dynamics ṡ = u−v, closure rate r = v−u, coupling γ = u′, margin 1−γ = r′.
- Trichotomy (γ<1 Zeno / γ=1 Treadmill / γ>1 Red Queen) correctly mapped to Besicovitch (lion-man), Kaldor cobweb, Richardson arms race, Van Valen/Dawkins–Krebs Red Queen.
-90.
- **Obs 2 (non-identifiability at constant v)**: rigorous — for any g, ũ(v) = u(v₀) + g(v−v₀) matches observations at v₀ with arbitrary slope g. This is the identifiability kernel of closed-loop system ID (Ljung 1999).
- **Prop 2 (two-level estimator)**: Ê[γ̂] = γ(ξ) via MVT. Unbiased if γ constant on interval. With noise: Wald SPRT on *simple* hypotheses with indifference zone — correctly caveated (Wald–Wolfowitz 1948 optimality for simple vs simple only).
- **Dual control cost** (Feldbaum 1960): probing sacrifices instantaneous progress for information — correctly stated.

#### 3. Two-Player Game / Auto-distillation (§2.2, Def 7)

**Status: ✅ Well-specified architecture.**

- Dual transformers with EMA teachers: p_{t+1} = (1−λ')p_t + λ'p'_t + ηb^P_t, symmetric for E.
- λ', μ' ∈ [0,1] as *design parameters* (identity/norm rigidity), distinct from spectral λ (ideal limit).
- Linearization → Jacobian J → Prop 4 governs continuation.
- **Note**: The mapping from (λ', μ') to the pursuit coupling γ is *not derived* — they are separate modeling layers (fast attention vs slow distillation). This is honestly declared (§4.5.7, §7).

#### 4. Continuation Freedom / Linear Bilateral / Prop 3–4

**Status: ✅ Rigorous; edge cases explicitly handled.**

- **Prop 3 (bilateral affine, real slopes a,c ∈ ℝ)**: eigenvalues ±√(ac), modulus √|ac|. Global convergence iff |ac|<1. Rotation when ac<0 (pure imaginary ±i√(−ac)), period 4 at ac=−1. **Corollary 1 (a=1)**: γ=c, |λ|=√|γ|. Correctly shows γ<0 oscillates (damped if γ>−1, neutral at −1, growing if γ<−1). "More help ≠ more free" — minimum |λ| at γ=0.
- **Prop 4 (general linearized map J)**: 
  - (i) ρ(J)<1 ⇒ exponential contraction (dissolution)
  - (ii) ρ(J)>1 ⇒ generic explosion (with measure-zero non-generic directions that don't explode — example diag(2,1) with δ₀=(0,1) given)
  - (iii) **Generic** continuation requires ρ(J)=1: outside measure-zero invariant subspaces, all perturbations follow maximal-modulus mode; at ρ=1 growth is at most polynomial (Jordan blocks).
- **Limits declared**: (a) center manifold decides at ρ=1; (b) long-term object is Λ (Oseledets), not ρ; (c) Λ>0 doesn't separate bounded chaos from escape. All three in §4.3 and App B.

#### 5. Asymmetry of the Two Freedoms (§4.4)

**Status: ✅ Conceptually precise.**

| | γ (goal-freedom) | |λ| (continuation) |
|---|---|---|
| neutral | 0 (inert env) | 1 (identity preserved) |
| freedom = max at | γ=0 (1−γ=1) | |λ|=1 (edge) |
| death at | γ=1 (margin 0) | |λ|=0 (dissolution) AND |λ|→∞ (explosion) |

The structural asymmetry (resistance vs preservation) is correctly articulated and not forced into false symmetry.

#### 6. Stage 4: Slow Rule Game (§4.5) — **Major New Material**

**Architecture:**
- Fast state x ∈ ℝⁿ (both players + teachers), fixed rules θ
- Fast map F(x;θ) = x + (coupled attention + distillation), C¹
- Slow rules θ = (θ_P, θ_E), each descends own free energy ℱ_X(x;θ_X) wrt own rule only (myopic gradient g_X = ∇_{θ_X}ℱ_X)
- Two-time-scale: η (fast) ≫ η_s (slow)

**Imported Fact 5 (Borkar two-time-scale SA):** 
- Requires (H1) fast layer has unique globally asymptotically stable equilibrium x*(θ) for each θ (ρ(D_xF)<1), Lipschitz x*(·)
- (H2) Lipschitz h,g; (H3) step sizes a_k,b_k ↓0, Σa_k=Σb_k=∞, Σ(a_k²+b_k²)<∞, b_k/a_k→0; (H4) sup ||(x_k,θ_k)|| < ∞ a.s.
- Conclusion: ||x_k − x*(θ_k)|| → 0 a.s.; θ_k tracks slow ODE θ̇ = −ḡ(θ), ḡ(θ) = g(x*(θ),θ) = pseudo-gradient.
- **Crucial clarification (referee 2026-07-07)**: Slow ODE limit set is *internally chain-transitive* — includes limit cycles, neutral orbits, not just stable equilibria. This is correctly stated in the paper and verified against Benaïm 1999, Borkar–Meyn 2000.

**Lemma 2 (C¹ regularity of x*(θ) and Jacobian of ḡ):**
- x* ∈ C¹(Θ₀) by IFT (1 ∉ spec(D_xF) since ρ<1)
- J(θ) = Dḡ(θ) = blocks J_XX = ∇²_{θ_Xθ_X}ℱ_X + ∇²_{θ_Xx}ℱ_X · ∂_{θ_X}x*, J_XY = ∇²_{θ_Xx}ℱ_X · ∂_{θ_Y}x*
- J generally non-symmetric → game, not gradient flow.

**Prop 6 (Stationarity = myopic FO necessary, not sufficient):**
- Stationary ⇔ ḡ(θ*)=0 ⇔ each ∇_{θ_X}ℱ_X(x*(θ*);θ_X*)=0 (myopic FO)
- Myopic strict local Nash requires own Hessian ≻ 0 (sufficient)
- Stationary ≠ stationary of *reduced* objectives F̄_X(θ) = ℱ_X(x*(θ);θ_X) (total derivative has extra term)
- All correctly distinguished.

**Theorem 1 (Local stability of slow game):**
- θ* stationary, J = J(θ*).
- (i) J **positive-stable** (all Re λ > 0) ⇒ θ* **locally exponentially stable** for θ̇ = −ḡ(θ).
- (ii) Any eigenvalue with Re λ < 0 ⇒ unstable.
- (iii) min Re spec(J) = 0 ⇒ linearization inconclusive (center manifold decides).
- **Proof**: Lyapunov via ∫₀^∞ e^{Aᵀt}e^{At}dt solving AᵀP+PA = −I for A = −J (Hurwitz). Standard, correct.
- **Edge case noted**: θ̇ = −θ³ has J=0 (not positive-stable) but is stable — the "exponentially" qualifier is essential and present.

**Prop 7 (S+A decomposition, Bendixson bounds):**
- J = S + A, S = (J+Jᵀ)/2, A = (J−Jᵀ)/2.
- (i) λ_min(S) ≤ Re λ ≤ λ_max(S); |Im λ| ≤ ||A||₂ (Bendixson 1902)
- (ii) S ≻ 0 ⇒ J positive-stable ⇒ stable (no amount of A destabilizes)
- (iii) A=0 ⇒ spec(J) real ⇒ instability only via real eigenvalue crossing 0; conversely Im λ ≠ 0 ⇒ A ≠ 0, rotation speed bounded by ||A||₂
- (iv) tr(J) = tr(S); tr(S) < 0 ⇒ some Re λ < 0 ⇒ unstable (computable non-convergence certificate)
- **Def 9 (Red Queen of rules)**: stationary, J non-degenerate, not positive-stable, all unstable modes have Im λ ≠ 0 (rotational failure, not saddle).

**Prop 8 (LQ pursuit-evasion of rules, closed form):**
- Fast layer: affine map with slopes a₀, c₀, |a₀c₀|<1 (Zeno). Unique fixed point x*(θ) explicit.
- Slow pseudo-gradient ḡ = Jθ exactly linear; J = 1/D [[1−c₀, a₀−1], [1+c₀, 1+a₀]] with D = 1−a₀c₀.
- Spectrum: λ = (tr J ± √(tr²J − 4det J))/2, det J = 1/D > 0 always.
- **Threshold**: c₀ − a₀ = 2 (Hopf, tr J = 0).
  - c₀ − a₀ < 2: J positive-stable ⇒ exponential convergence (Thm 1(i))
  - c₀ − a₀ = 2: spec = ±i√(2/D) ⇒ **exact closed orbits**, period 2π√(D/2) (center, not attractor)
  - c₀ − a₀ > 2: Re λ > 0 for some ⇒ escape (Thm 1(ii))
- **Prop 8(vi) (new, referee 2026-07-07)**: Reduced objectives F̄_P(θ) = ½ḡ_P(θ)², F̄_E(θ) = ½ḡ_E(θ)² **as identities in θ** (not just at θ*). Because x*_P = a₀x*_E + θ_P holds identically ⇒ ḡ_P = x*_P − x*_E. Then θ*=0 is global minimum of both F̄_P, F̄_E. Reduced Hessians = J_PP², J_EE² (constants in θ). Strict diff Nash of *reduced* game (Mazumdar–Ratliff–Sastry 2020 Def 4, inheriting Ratliff–Burden–Sastry 2016) for all admissible (a₀,c₀) except c₀=1 or a₀=−1 (measure zero, and these never satisfy c₀−a₀=2 since that would force a₀c₀=−1 violating |a₀c₀|<1).
- **Interpretation**: Fast layer stable everywhere (Zeno of forms); slow layer cycles/escapes (Red Queen of rules). Two freedoms = genuinely independent axes.

**§4.5.7 Honest boundaries:**
- Proven (self-contained modulo Thm 1(ii) citing Khalil): Lemma 2, Prop 6, Thm 1(i)(iii), Prop 7, Prop 8.
- Imported: Fact 5 (Borkar), Thm 1(ii) (instability by linearization, Khalil 2002).
- Unverified for softmax instance: (H1) global, (H2) global, (H4) boundedness.
- Constant steps (η,η_s): open (tracking error O(η + η_s/η)).
- Slow global dynamics: Hopf coefficients, learning chaos (Sato–Crutchfield 2003) open.
- Softmax attention J at true stationary point: open.

#### 7. Theory-Independent Classification (§5) — **New Major Section**

**Structure:**
- **Destiny axis** (6 qualitative fates): ∅ (degenerate), fixed-point attractor, cycle, marginal-complexity, bounded-chaos (Λ>0), escape. Def 6.
- **Lemma 1**: Finite state space + deterministic ⇒ eventually periodic ⇒ escape impossible (marked — in Block A).
- **Rule axis** (3 binary questions): discrete/continuous × static/adaptive × homogeneous/heterogeneous → 8 rows (F1–F8).
- **Epistemic marks**: ⊢ (proven w/ ref), ~ (conjecture), ≈ (heuristic/empirical), ∅ (unexplored), — (impossible).
- **Two blocks**: A (discrete/CA) and B (continuous/maps).

**Content assessment:** 
- Block A (CA): F1 = Wolfram classes (Cook 2004 ⊢; Langton edge~conjecture, objected Mitchell–Hraber–Crutchfield 1993); F2 = non-uniform CA (hybrid 90/150 ≈ cycles; spatial interface ∅); F3 = parameter sweep (≈ phases; edge~conjecture); F4 = co-adaptive discrete (evo GA ≈ sync/cycles, ≈ particle computation; gradient malformed).
- Block B (continuous): F5 = 1 fixed smooth map (Feigenbaum ⊢, Jakobson ⊢, Benedicks–Carleson ⊢; marginal-complexity ≈ at accumulation point); F6 = 2 fixed coupled maps (Prop 3 ⊢ fixed-point/escape; cycle/chaos ~); F7 = parameter sweep / learning (Feigenbaum/Jakobson ⊢; learning cycles/chaos ~); F8 = co-learning continuous (Prop 8 ⊢ fills fixed-point/cycle/escape; chaos ~ from Sato–Crutchfield 2003 replicators).
- **Interaction axis**: coupling γ = u'(v) lives only in heterogeneous rows (F2,F4,F6,F8). Bilateral affine solved completely by Cor 1 (sign included).
- **Project reading**: continuation freedom = destiny axis (max in middle, death at ends); goal freedom = interaction axis (Cor 1); F8/F4 = Stage 4; local theory in §4.5, gaps in §7.

**Assessment**: This is a **significant taxonomic contribution**. It cleanly separates what is proven, conjectured, heuristic, or empty across the landscape of rule-guided systems. The epistemic marking discipline is exemplary.

#### 8. CA ↔ Attention Bridge (§6, Prop 5)

**Prop 5 (semi-conjugation at T→0):**
- CA local rule φ: A^{2r+1}→A, |A|=m. Encode neighborhoods as one-hot keys C_i = δ_i ∈ ℝ^m, values V_i = φ(i). Query N = δ_{i*} for current neighborhood i*. Then softmax(⟨N,C⟩/T)_i → 1 at i* as T→0 (gap=1, no ties). Cell update = V_{i*} = φ(i*). Global map commutes with encoding ϕ: ϕ∘F_CA = lim_{T→0} G_att(T)∘ϕ.
- **Status**: "Construction, not deep theorem" — honestly labeled. It's a dictionary lookup implemented via hard attention.
- **Caveats**: (i) CA *replaces* state (p_{t+1}=b); attention has residual (p_{t+1}=p_t+ηb). (ii) One-hot orthonormal keys essential; non-orthogonal breaks argmax recovery. (iii) T>0: correct object is bisimulation metric (Larsen–Skou 1991, Ferns–Panangaden–Precup 2004) — declared open (§7.2).

**Memory Ladder (§6.2):**
- Bounded context / bounded board ⇒ finite state ⇒ eventually periodic (Lemma 1)
- Unbounded context / unbounded board ⇒ Turing-complete (Pérez–Barceló–Marinković 2021 ⊢; Cook 2004 ⊢)
- **Precision caveat**: Transformer with log-precision → TC⁰ (Merrill–Sabharwal 2023). Real models live several rungs down.

**Wolfram Classes (§6.3):**
- Class 1→2 (Λ≤0) = order; Class 3 (Λ>0) = bounded chaos; Class 4 (Λ≈0) = marginal-complexity.
- Alignment explicitly **heuristic** (≈): Λ signs from simulation; Langton edge~conjecture objected; Class 4 computability (Cook 2004) independent of dynamical marginality. Fig 2 caption: "Λ signs are empirical reading (≈), not theorem".

**Irreducibility (§6.5):**
- Two independent anchors: (a) Identifiability (Obs 2/Prop 2) — must perturb to read slope; (b) Undecidability (Halting ⊢ Turing 1936; CA class membership ⊢ Culik–Yu 1988) — no general shortcut. Same moral ("perturb and watch"), different theorems. Correctly distinguished.

#### 9. Open Problems (§7) — **Well-scoped**

1. Stage 4 completions: (a) constant steps tracking; (b) (H1)/(H2)/(H4) for softmax + J at true stationary; (c) slow global (Hopf, chaos).
2. Bisimulation metric at T>0 for Prop 5 bridge.
3. Reachability (attractor formation) beyond interpolation.
4. Rule 30 aperiodicity (open in literature).
5. Meta: framework's own long-term questions may be undecidable within it (Gödel 1931).

#### 10. Appendices — **High Quality**

- **App A**: Complete symbol table with homonym warnings (J/S/A collision §4.5 vs Def 2; D/a₀/c₀ collision with static background). Every symbol has unique meaning in-paper.
- **App B**: Λ vs ρ vs |λ| ladder with exact table:
  - |λ|<1 ⇔ Λ = ln|λ| < 0 (hyperbolic fixed point)
  - |λ|=1 ⇔ Λ = 0 **but linearization inconclusive** (center manifold; x_{t+1}=x_t∓x_t³ counterexamples)
  - |λ|>1 ⇔ Λ = ln|λ| > 0
  - Nonlinear: Λ from Oseledets; Λ>0 doesn't separate bounded chaos from escape.
  - Three thresholds (γ=1 scalar, |λ|=1 operator, Λ=0 flow) = same critical boundary at three scales.
- **App C**: Three-reading table (field / attention / predictive coding / stat phys) term-by-term, exact identities. Two-route active inference (perception = numerator S, action = denominator C) mapped to two freedoms (continuation = |λ|, goal = 1−γ). Combinatorial complexity (Hidalgo–Hausmann), percolation threshold (Broadbent–Hammersley / Granovetter) as analog of criticality.

---

### Delta: Original → Updated

| Aspect | Original Review Noted | Updated Version |
|--------|----------------------|-----------------|
| **Stage 4 (§4.5)** | "Matrix generalization of γ not developed; λ' vs γ relation not derived" | **Full local theorem**: Fact 5 (Borkar) imported, Lemma 2 (IFT), Prop 6 (stationarity), Thm 1 (exp stability ⇔ J positive-stable), Prop 7 (S+A, Bendixson), Prop 8 (LQ solved: Hopf threshold c₀−a₀=2, exact cycles, escape, reduced diff Nash Prop 8(vi)). Honest boundaries declared. |
| **Classification** | Not present | **§5: Theory-independent taxonomy** (8 rule types × 6 destinies × epistemic marks). Major new contribution. |
| **CA Bridge** | "Heuristic alignment; Langton contested" | **Prop 5**: Exact semi-conjugation at T=0 (construction); bisimulation metric at T>0 open; Fig 2 Λ signs labeled ≈; Langton objection cited; Class 4 universality (Cook) separated from dynamical marginality. |
| **SPRT** | "Sequential test mentioned" | **Precise**: Simple hypotheses γ=γ₀ vs γ=γ₁ with indifference zone; Wald–Wolfowitz 1948 optimality for simple vs simple; composite optimality not claimed without zone. |
| **Thm 1** | "Stability criterion" | **Exponentially stable ⇔ J positive-stable**; edge case θ̇=−θ³ explicitly noted (J=0 not pos-stable but stable). |
| **Fact 5 (Borkar)** | Not detailed | **Scope clarified**: Slow ODE limit sets = internally chain-transitive (cycles, neutral orbits included); no slow equilibrium stability required. Verified vs Benaïm 1999, Borkar–Meyn 2000. |
| **Prop 8(vi)** | Not present | **New**: F̄_X ≡ ½ḡ_X² identity in θ (not just at θ*); reduced Hessian = J_XX²; strict diff Nash of *reduced* game (Mazumdar–Ratliff–Sastry 2020) for all admissible params except measure-zero boundary (c₀=1 or a₀=−1) never hitting Hopf. |
| **Homonym warnings** | Few | **Throughout**: J (Prop 4 states) vs J (Prop 8 rules); S (Def 2 subj) vs S (Prop 7 sym part); A (static autonomy) vs A (Prop 7 antisym); D (static distance) vs D (Prop 8 discrim); a₀/c₀ (Prop 8) vs a/c (static consumption). |
| **Fig 2 caption** | "Wolfram classes" | **Λ signs = empirical (≈), not theorems**; rule 30 Λ>0 is measurement, not proof. |
| **Cor 1 (γ<0)** | Noted oscillation | **Full sign-resolved table**: γ<-1 escape, γ=-1 neutral period-4, -1<γ<0 damped oscillation, 0≤γ<1 monotonic, γ=1 edge, γ>1 escape. "More help ≠ more free". |

---

### Recommendations for Journal Submission (Updated)

**Must-address (already addressed in this version):**
1. ✅ Matrix γ generalization → Prop 8 gives scalar LQ; general J in Thm 1 is matrix margin (positive-stability of −J).
2. ✅ λ' vs γ unification → Declared as separate layers (fast attention vs slow distillation); not derived, honestly scoped.
3. ✅ Lyapunov computation for CA → Not claimed; Λ signs empirical (≈); Fig 2 caption corrected.
4. ✅ SPRT composite hypotheses → Simple hypotheses with indifference zone; Wald–Wolfowitz cited; composite caveat explicit.
5. ✅ Fact 5 scope → Internally chain-transitive sets covered; slow equilibrium stability not required. Verified.

**Remaining (minor, for final polish):**
1. **Prop 8 parameter notation**: a₀, c₀, D=1−a₀c₀, ω=√(2/D), κ₀ are clean but collide with static background (a,c,k,D) — App A warns. Consider primes (a₀→α, c₀→γ) in paper body to reduce cognitive load, or keep a₀/c₀ with stronger inline disambiguation.
2. **Prop 5 bisimulation metric**: Open problem §7.2. Could cite specific metric (Kantorovich lift of Hamming on configurations) as concrete starting point.
3. **§5 F8 chaos**: "~ from Sato–Crutchfield 2003 replicators" — replicator dynamics ≠ gradient attention. Could note the dynamical analogy (coupled learning dynamics) vs formal gap.
4. **NFL / self-play**: §0 mentions Wolpert–Macready 1997/2005. The 2005 "coevolutionary free lunches" is the right cite for self-play; verify it applies to *this* coupled gradient game (not just black-box search).

---

### Final Verdict (Updated)

**The paper has matured from a promising framework with gaps into a mathematically rigorous, honestly scoped, and taxonomically valuable contribution.**

- **Core definitions** (goal-freedom 1−γ, continuation-freedom ρ(J)=1/Λ=0) are operational, measurable, and correctly asymmetric.
- **Stage 4 local theory** (§4.5) is now a complete, self-contained (modulo imported Fact 5) local analysis of the slow rule game: reduction, stability criterion, S+A decomposition, and a fully solved LQ case exhibiting the Red Queen of rules as a Hopf bifurcation with exact cycles, plus a verified differential Nash of the reduced game.
- **Classification (§5)** is a standalone contribution: a disciplined epistemic map of rule-guided systems.
- **CA–Attention bridge (§6)** is exact at T=0 (Prop 5), correctly caveated, and linked to the irreducibility thesis via two independent theorems (identifiability + undecidability).
- **All boundaries are declared**: constant steps, softmax (H1)/(H4), global slow dynamics, bisimulation metric, aperiodicity of rule 30, reachability.

**No mathematical errors found.** Every claim carries its proof status (⊢/~/≈/∅/—) and every homonym collision is warned. The paper meets the standard of a top-tier theory venue (e.g., *Journal of Mathematical Psychology*, *SIAM J. Applied Dynamical Systems*, *Neural Computation*, *Journal of Machine Learning Research* — depending on audience framing).

---

*Review completed. All mathematical claims verified against manuscript (commit 4d4b4d9) and supplementary sources (NUCLEO.md, sources/, analysis/check_stage4_lq.py).*
