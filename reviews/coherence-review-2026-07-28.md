# Coherence review — top math journal referee lens, 2026-07-28

## Verdict

Epistemic hygiene is exceptional (`⊢/~ /≈/∅/—` vocabulary, explicit frontiers in
§4.5.8/§5, honest negative results, Coq with 0 admits). The project knows what it
doesn't know. The core architecture (two registers, DESIGN.md, NUCLEO.md backbone)
is internally coherent. The main gaps are structural, not errors.

---

## 1. First-order: what's solid

- Epistemic status vocabulary (`⊢/~ /≈/∅/—`) throughout all documents
- Coq verification (9 theories, 0 admits) — genuine intellectual hygiene
- Honest negative results: Obs. 5 (`b^P∧b^E ≠ B_A`), Obs. 4 (`⟨κ⟩₀` vs `γ` are free)
- Staged H1 approach (§4.5.7, §4.5.7bis, §4.5.10) — transparent about what's open
- DESIGN.md two-register strategy: paper untouched, labs governed by design system
- NUCLEO.md as single source of truth for conceptual backbone
- MAPA_CONCEPTUAL.md as graph of 52 objects × 69 relations with epistemic status per edge

---

## 2. Second-order: missing connections

### A. The γ=0 / |λ|=0 anti-correlation surface (paper §4.4)

The paper notes asymmetry: `γ=0` is maximal freedom-de-meta, `|λ|=0` is annihilation.
This implies the two freedoms are **anti-correlated at the extremes** — an agent
maximizing `1-γ` (inert environment) faces `|λ|=0` (disappearance). An agent at
`|λ|=1` (persistence) has unconstrained `γ`. This creates a fundamental trade-off
surface that is **never plotted**: what is the Pareto frontier of `(1-γ, |λ|)`?
Is it convex? The paper has the machinery to ask this but doesn't.

**Fix:** Add a subsection (e.g., §4.6 or §5 item) characterizing the feasible region
of `(1-γ, |λ|)` under the model constraints, even if only conjecturally.

### B. Chaos impossibility at m=2 → "rich continuation requires m≥3" (NUCLEO §8, Prop. 15, sources/juego-lento-literatura-externa.md §6)

Prop. 15 proves that for the slow rule-game, bounded chaos is **impossible** at
`m=2` (Poincaré–Bendixson). The conceptual corollary — that qualitatively rich
continuation (Class-4-like, universal computation) requires `m≥3` — is stated in
sources/ but **never enters the paper's main argument**. The Theocharis 1960
connection (Cournot m≥3 ⇒ instability) is cited as precedent in the appendix but
never woven into the narrative.

This is arguably one of the most exciting results of the whole framework: the
**dimensionality of rule-space determines the possible richness of freedom**.
It belongs in the main text, not a footnote.

**Fix:** Promote to paper main text (end of §4.5 or in §5 open problems). Frame
as: "the dimensionality of the rule space `Θ` sets an upper bound on the
qualitative complexity of the learning dynamics — at `m=2`, only fixed points,
cycles, and escape are possible (Prop. 15); at `m≥3`, bounded chaos joins the
repertoire."

### C. The two Red Queens share a deeper structural pattern (Prop. 18, §4.5.5 note)

Prop. 18 proves RR1 (`γ>1`) and RR2 (`A≠0` rotacional) are formally independent.
But they both arise from the **same partition `S/C` read two scales**: RR1 on `C`
(effort/conditions), RR2 on `S` (rules/subjectivity). The paper notes this but
doesn't exploit it. This is a **second-order bifurcation** — crossing `Re λ = 0`
in rule-space is the same *kind* of event as crossing `γ=1` in state-space,
lifted one level.

Options: (a) formalize as renormalization-group-like scale invariance of the
threshold-at-1 pattern, or (b) explicitly refute that such invariance holds.
Leaving it as a note undersells the architecture's unity.

**Fix:** Add a short subsection or remark formalizing the scale-lifting pattern,
or explicitly state why it's not formalizable.

### D. The two Clifford algebras (Λ²(Θ) vs Λ²(ℝᵈ)) are never distinguished (Def. 10 vs Lema 3/Cor. 2)

`B_A` lives in Λ²(Θ) — the cotangent space of **rule-space**. `α_mv` lives in
Λ²(ℝᵈ) — **state-space**. They are different kinds of geometric objects (a 2-form
vs a bivector). The paper correctly reports that Obs. 5 refutes literal
identification, but never explains *why* they are necessarily different. The
reason is precisely this space distinction.

**Fix:** Add a remark in Ap. L or Ap. M: "`B_A` and `α_mv` live in different
Clifford algebras — Λ²(Θ) vs Λ²(ℝᵈ) — so their non-identification (Obs. 5) is
structurally necessary, not an accidental failure of the LQ case."

### E. NFL theorem cited but never integrated into main narrative (NUCLEO §0, MAPA_CONCEPTUAL)

NFL says no subjectivity dominates on average across all environments. The paper's
claim is that *in a specific coupled game*, the coupling `γ`/`|λ|` determines the
winner. This is precisely the coevolutionary "free lunch" of Wolpert–Macready 2005.
The paper should frame itself as **characterizing when the NFL barrier breaks**.

**Fix:** Add a sentence or paragraph in §1 or §5: "The No Free Lunch theorem
(Wolpert–Macready 1997) says no `S` dominates across all `E`. The contribution of
this framework is to show that *in a specific coupled game*, `γ`/`|λ|` determines
who wins — a coevolutionary free lunch in the sense of Wolpert–Macready 2005."

---

## 3. Third-order: overlooked ideas / structural refinements

### F. The `(H(w), |{distinct V_i}|)` aliveness diagnostic (Obs. 8 + Ap. D + Ap. C)

Obs. 8 says optionality = `H(w)` (under sampling reading), bounded by `ln|{V_i}|`.
The insight that `H(w)→0` with `|{V_i}|>1` means "alive but focused" while
`H(w)→0` with `|{V_i}|=1` means "dead" is scattered across two appendices and
a note. These together define a **complete 2D diagnostic for aliveness** that
the paper never states as such.

**Fix:** Collate into a single definition or observation: "The pair
`(H(w), d := |{distinct V_i}|)` diagnoses aliveness: `(0,1)` = dead (`</s>`),
`(0,>1)` = alive-but-focused, `(>0,>1)` = exploratory, `(>0,1)` = impossible
under Def. 1." Add a figure or table.

### G. No measurement protocol for |λ| analogous to Prop. 2's two-level test for γ

Prop. 2 gives an explicit sondeo protocol for `γ`. Props. 12/17 give protocols
for the *rule-space* Jacobian `A`. But `|λ|` (state-space persistence) has no
operational measurement protocol. Fluctuation-dissipation (Ap. C) measures
sensitivity to *needs* (`∂b/∂N`), not `|λ|`. This is an asymmetry in the paper's
operational claims.

**Fix:** Either (a) add a protocol for measuring `|λ|` (perturbation of `p` and
observation of decay/growth rate), or (b) explicitly state why no such protocol
exists (e.g., "`|λ|` requires observing `E p` directly, which is not generally
accessible to the agent").

### H. Dissonance of rules (paper §5 item 6, Plomp–Levelt) — machinery already exists

Prop. 8's LQ case has distinct "frequencies" from the fast layer
(`±√(a₀c₀)`). Generalizing to distinct imaginary frequencies per player yields a
beat frequency — the exact analog of sensory dissonance. The paper has the
machinery but doesn't apply it.

**Fix:** Add a short paragraph: "In the LQ case (Prop. 8), the fast layer has
eigenfrequencies `±√(a₀c₀)`. If `P` and `E` have distinct `(a₀,c₀)` pairs, the
beat frequency is `|ω_P − ω_E|` — the exact analog of Plomp–Levelt dissonance.
Generalizing to arbitrary `m` gives a candidate geometric theory of
rule-dissonance." Or explain why this is harder than it looks.

### I. Three limits to prediction are conflated (NUCLEO §8)

The paper uses "predecir exige correr" as a single slogan but bundles three
mathematically distinct phenomena:
1. **Undecidability** (Turing/Culik–Yu 1988): no algorithm decides CA class for all rules
2. **Non-identifiability** (Obs. 2): at fixed `v`, `γ` is not point-identified
3. **Computational irreducibility** (Wolfram): no shortcut for `x_{t+1}` except running the rule

These have different remedies (sondeos vs. accepting simulation vs. accepting
undecidability) and different practical implications.

**Fix:** Add a short subsection (e.g., §5 item 9 or an appendix) explicitly
disentangling the three, with a table showing each phenomenon, its formal
content, its remedy, and the entity it bounds (prediction / identification /
simulation).

### J. DESIGN.md two-register strategy lacks formal cross-verification

The paper and labs have no cross-verification mechanism. `build_*_lab.py` scripts
could theoretically drift from the paper's mathematical definitions. There is no
test saying "lab X correctly implements Definición Y."

**Fix:** Add a commented checklist in `tests/` mapping each lab's visualization
to the paper's definitions. Even a README note suffices.

### K. NUCLEO.md §12 (exploración) contains promotable results

Several results in §12 should be promoted to the paper:
- Balduzzi SGA: `J=S_J+A` is *literally* Balduzzi's symplectic gradient adjustment
- Ecological reactivity: `λ_max(S_J)` = Neubert–Caswell 1997
- Dirac-GAN: Prop. 8's consensus optimization = Mescheder 2018
- Corolario 5 predicts a testable scaling law: cycle period `∝ (1−ρ²)^{−1/2}`

**Fix:** Move each to the paper's main text or appendix with proper citation, or
add a note: "The following connections are established but not developed in
this work (see sources/ for details)."

---

## 4. Structural risk: (H1) gap

The paper's central technical result (Teorema 1) is conditional on (H1) — unique,
globally stable fast-layer equilibrium `x*(θ)`. For the **additive real attention
recursion of Definición 1**, (H1) is:

- **False** in the one closed-form case (Obs. 9, Ap. G.17)
- **Not verified** for general softmax (§4.5.10)
- **True** only under relaxed wiring (`λ'=1`, Hopfield-like, §4.5.7bis) or relaxed
  kernel (linear attention, §4.5.7)

The paper is transparent about this, but the gap is structural: Teorema 1
currently applies to a *different system* than the one Definición 1 defines.
A top referee will press hardest on this.

**Fix:** Open §4.5 with an explicit statement: "The additive recursion of
Definición 1 with `λ'=0` does NOT satisfy (H1) in the one case where it has been
tested (Obs. 9). The results of this section apply to the relaxed dynamics of
§4.5.7/§4.5.7bis. Work on the `λ'=0` case is open (§4.5.10)." This is already
almost said, but not in one place.

---

## Summary table

| # | Finding | Type | Location | Priority |
|---|---------|------|----------|----------|
| A | γ/|λ| trade-off surface never characterized | missing connection | paper §4.4 | medium |
| B | m=2 chaos impossibility → m≥3 richness never promoted | missed promotion | Prop. 15, sources/ | **high** |
| C | Two Rojas share scale-lifting pattern, never formalized | structural gap | §4.5.5 note | medium |
| D | Two Clifford algebras never distinguished | clarity | Ap. L/M | low |
| E | NFL never integrated into main narrative | framing | NUCLEO §0 | medium |
| F | (H(w),|{V_i}|) aliveness diagnostic never stated | missed synthesis | Obs. 8, Ap. C/D | **high** |
| G | No measurement protocol for |λ| | operational gap | Prop. 2 vs §4 | medium |
| H | Dissonance machinery exists but unused | missed application | paper §5 item 6 | low |
| I | Three limits to prediction conflated | conceptual clarity | NUCLEO §8 | medium |
| J | No lab↔paper cross-verification | process gap | DESIGN.md | low |
| K | NUCLEO §12 promotable results | missed promotion | NUCLEO §12 | medium |
| (H1) | Teorema 1 applies to different system than Def. 1 | **structural risk** | §4.5 | **critical** |
