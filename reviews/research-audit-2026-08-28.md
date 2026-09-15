---
title: Research audit — libertad
date: 2026-08-28
scope: Full project review — intellectual value, incentive alignment, open problems, recommendations
---

# Research Audit: Libertad (Quantified Freedom)

## 1. What the project is

A paper that defines and quantifies "freedom" for coupled dynamical systems — two
components, each with its own threshold at "one":

- **Freedom-of-goal** $\mathcal{L} = 1 - \gamma$: can I change the world?
  $\gamma = u'(v)$, the slope of the environment's reaction curve.
- **Freedom-of-continuation** $|\lambda| = 1$: can I keep being myself while I try?
  Spectral edge $\rho(J) = 1$, Lyapunov exponent $\Lambda = 0$ in the nonlinear regime.

The key identity: transformer attention $\operatorname{softmax}(QK^\top/T)V$ *is*
Lewin's field theory $B = f(P,E)$ (Observation 1, a definitional unpacking — the
content is in the modeling, not the algebra).

Two worked cases on real rules/data:
1. Cellular automata = attention at $T = 0$ (Proposition 1, under Gram
   self-dominance).
2. life2vec (Savcisens et al. 2024) as the autoregressive sequence model reading
   life as a sequence of events.

**The paper's own summary of its contribution** (§0, lines 26–31):
> "El resultado es el marco, no los teoremas. Cada resultado formal de este trabajo es,
> tomado por separado, elemental —álgebra lineal, teoría de juegos de dos personas,
> aproximación estocástica importada, sin matemática nueva—. Lo que no existía antes es la
> definición operativa que los conecta de punta a punta."

This is accurate and honest.

## 2. What's genuinely good

### 2.1 Honest scholarship

The paper says what it is and isn't. Every result is individually elementary. The
contribution is the framework, the definitions, and the exact boundary between proved,
open, and false. The $\vdash/\emptyset$ system in §6.4 is unusually good practice —
most papers don't track their own gaps this precisely.

### 2.2 Coq formalization

112 theory files (81 WASM + 31 native mathcomp), 0 `Admitted` (outside `coq/tests/` which
is flagged broken). This is a remarkable verification effort:

- Real spectral theorem for antisymmetric matrices (general dimension)
- Baillon-Haddad descent lemma for the real field
- Gram-Schmidt with span preservation, orthonormality, and matrix representation
- Bendixson decomposition in general dimension
- Fluctuation-dissipation identity (general dimension)
- Krasnoselskii-Mann convergence (abstract fixed-point combinator)
- Constant-step tracking theorem (discrete → ODE bridge)

Each of these is a non-trivial formalization. The dual toolchain (jsCoq/WASM +
native mathcomp) and the bridges between them represent significant engineering.

### 2.3 The framework itself

The two-freedom decomposition ($\mathcal{L}$ and $|\lambda|$) applied to attention is a
genuine conceptual contribution. It makes "freedom" measurable rather than metaphorical.
The connection between Conway's Game of Life and transformer attention at $T = 0$ is
surprising and well-established (Proposition 1, verified in Coq).

### 2.4 Working interactive labs

Seven interactive HTML simulations in `artifacts/web/` — not stubs, fully functional.
The periodic table of rule-guided systems (Apéndice E) is a real classification tool.

## 3. The (H1) question: why its failure doesn't break the theory

### 3.1 What (H1) says

(H1) is a hypothesis for Theorem 1 (the slow game stability theorem). It requires:
the fast layer (attention) has a unique, globally stable fixed point for every rule
configuration $\theta$. $\rho(D_x F) < 1$ everywhere.

### 3.2 What's true about (H1)

| Regime | (H1) status | Mechanism |
|---|---|---|
| Satiated branch ($V_i = cW_q^\top C_i$, $c < 0$) | **True globally** | Attention = gradient descent on convex $\ln Z$. Baillon-Haddad + Opial. |
| Neighborhood of satiated branch (Observation 11bis) | **True locally** | Monotone non-gradient, survives perturbation. |
| Free field, centered keys (Observation 8) | **False in open ball** | $\rho \ge 1 + (\eta/T)[\lambda_{\min}(\Sigma_C) - \text{perturbation}] > 1$. System repels. |
| Free field, general | **Unknown** | The genuine open problem. |

### 3.3 Why this doesn't break the theory

The theory has three layers, not one:

1. **Definitions 1–4** (the two freedoms) — definitions. They don't need (H1). They
   work for any coupled system. $\gamma$ and $|\lambda|$ are measurable regardless.

2. **Observations 1–4, Propositions 1–4** (instantaneous behavior, local
   characterization) — these describe what's happening *right now*. Attention = field
   theory. Freedom-of-goal = margin $\mathcal{L}$. Freedom-of-continuation = spectral
   edge. All proved without (H1).

3. **Theorem 1** (slow game: can you rewrite rules and stay stable?) — conditional on
   (H1). Finding where (H1) fails is the theory *working as designed*: it tells you
   exactly which systems can sustain self-rewriting rules and which can't.

**Analogy:** Saying "(H1) is false in general" is like saying "not every ODE has a
globally unique solution." That doesn't break ODE theory — it tells you where
Picard-Lindelöf applies and where it doesn't. The theory's value is in *characterizing
the boundary*, not in assuming everything works everywhere.

**What (H1) being false actually means for the paper:**
- The definitions of freedom still work in any system.
- The instantaneous results (attention = field theory, Price decomposition,
  fluctuation-dissipation) are all proved without (H1).
- The slow game theorem is *conditional* — "IF (H1) holds, THEN stability."
- Finding where (H1) fails is a *result*, not a failure.
- The satiated branch is a real, non-trivial class (not a toy) where (H1) is fully
  proved.

### 3.4 What remains open in the free field

The genuine open problem: for $V$ *genuinely free* (no relation to $C$), does a
stable equilibrium exist? Partial results:
- (H1) is false in an open ball around $V = C$ (Observation 8).
- (H1) is true on the satiated line $V_i = cW_q^\top C_i$, $c < 0$ (Observation 11).
- (H1) is true in a neighborhood of the satiated line (Observation 11bis).
- The gap between "near satiated" and "far from centered" is the real frontier.

## 4. What's NOT worth doing

### 4.1 Closing remaining $\emptyset$ cells in Coq — diminishing returns

The remaining gaps are peripheral:

| Gap | Why it's not load-bearing |
|---|---|
| Differentiating softmax (Apéndice K.3) | The formula $D_p b = (1/T)\text{Cov}_w(V,C)W_q$ is a calculation, not a theorem. |
| Proposition 9(i)/(vi) | Edge cases in the LQ classification. |
| Observation 10 combinatorial realizability | Algebra is done; only the combinatorial argument (varying $\{e_i\}$ realizes all symmetric matrices) is missing. |
| Apéndice K.14 full assembly | Core quantitative bound is proved; only the 3-step assembly is $\emptyset$. |

The cost is enormous. You've already spent weeks on the Gram-Schmidt construction and
spectral theorem — results that are *well-known*. Verifying them in Coq proves Coq
skills, not new mathematics.

### 4.2 Classical imports

Brouwer, Opial, and Lyapunov certificate existence are imported as hypotheses. This is a
deliberate scope decision documented in the Coq README. Importing them is standard
practice in mechanized mathematics (same pattern as Hecho 5/Borkar). Attempting to
prove them in this project would be a separate research effort, not part of this paper.

## 5. What IS worth doing

### 5.1 Publish the paper

The manuscript is mature enough. The framework is clear, the two worked examples are
substantial, the Coq formalization is a strong supplement. A venue like:
- **CPP / ITP** for the Coq formalization (mechanized reasoning community)
- A dynamical systems or AI theory venue for the framework paper

### 5.2 Empirical validation

The ROADMAP mentions a PyTorch "Lewin-former" implementation. This doesn't exist yet.
The Coq proofs verify known mathematics — what would be *genuinely new* is running the
framework on real attention models and measuring $\gamma$ and $|\lambda|$ in practice.

Concrete steps:
1. Implement the two-freedom measurement on a trained transformer.
2. Measure how $\gamma$ and $|\lambda|$ change with temperature $T$, layer depth, and
   training stage.
3. Test whether the satiated-branch predictions (gradient descent convergence) hold in
   the regimes where $V \approx cW_q^\top C$.

### 5.3 Polish for human readers

The 4573-line manuscript is dense. Consider:
- A shorter version (the core 4 definitions + 2 examples + Theorem 1 + the (H1)
  map) for the main paper.
- Keep the full appendices as supplementary material.

### 5.4 Ship it

The biggest risk is not that the theory is wrong — it's that perfectionism on the
verification side delays the thing that would actually matter: getting the framework in
front of people who might use it, extend it, or refute it.

## 6. Incentive alignment check

| Real incentive | Apparent incentive |
|---|---|
| Publish a novel framework | Close every Coq gap |
| Measure freedom in real models | Build 17th piece of Gram-Schmidt |
| Get feedback from the community | Iterate on the same 4573 lines |
| Move to the next research question | Perfect the current one |

The Coq work is *satisfying* — each QED is a small victory. But diminishing returns are
real. You've proven you can formalize. The question is whether formalizing *known
results* serves the paper's goal, or whether it's become the goal itself.

**Recommendation:** The framework is worth publishing. The Coq formalization is
impressive but past the point of marginal scholarly value. The remaining $\emptyset$ cells
are not load-bearing. Ship it.

## 7. Summary verdict

- **The framework is genuine.** Two measurable components of freedom, applied to real
  systems, with honest gap tracking.
- **(H1) being false is a result, not a failure.** It tells you exactly where the slow
  game theorem applies and where it doesn't.
- **The Coq formalization is exceptional but past peak marginal value.** 112 files, 0
  Admitted — you've proven the point. More files verify known math, not new math.
- **The real gap is empirical.** No measurement of $\gamma$ or $|\lambda|$ on a real
  attention model exists yet. That would be genuinely new.
- **Ship it.** The paper is mature. The risk is perfectionism, not correctness.
