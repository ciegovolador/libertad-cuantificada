# Conceptual review for publication: Nature and/or a top math journal (2026-10-08)

Scope: conceptual, not stylistic. Read live: `manuscript/paper.md` (84,533 words), §Resumen,
§1–§1.1, §4.5, §6.1, K.7, the moment-order passage in K.13, `NUCLEO.md` head, `PLAN.md`,
`reviews/deep-review-publishability-2026-09-11.md` and its response. This review builds on the
2026-09-11 review. It does not repeat that review's P0 list, which deals with whether the
claims are honest. This one asks whether the content is shaped like a paper either venue
would publish.

**Verdict in one line.** The project contains one or two papers a top journal could accept.
The manuscript is a different thing: an 84k-word research notebook with a ledger attached.
The main conceptual move is to **change what the paper claims as its theorem**. Polishing the
current headline won't get it there.

---

## C0 — Venue reality (blocking, not fixable by editing)

| Venue | Requires | Current state |
|---|---|---|
| Nature (main) | ~3–5k words, one surprising empirical finding of broad interest, data | No headline measurement on a real system. Obs. 2 / Prop. 2 is a protocol, and the paper itself grounds it in the mean value theorem. Fly and LifeGPT arcs test Def. 1, not the freedom quantities (memory: *fly arc tests Definition 1, not 7*). |
| Annals / Inventiones / JAMS / Acta | One deep, unconditional theorem | The flagship "Teorema 1" (K.7) is Lyapunov's indirect method applied to the ODE θ̇ = −ḡ(θ): (i) positive-stable ⇒ exponentially stable, (ii) unstable eigenvalue ⇒ unstable, (iii) inconclusive on the edge. That is textbook (and Mazumdar–Ratliff–Sastry 2020 for games). A referee reads it as "the main theorem is known". |
| Realistic top tier | — | SIAM J. Appl. Dyn. Syst., J. Nonlinear Sci., Math. Programming / SIAM J. Control Optim. (games), Nature Machine Intelligence / Nature Human Behaviour **Perspective** (concept piece, no new data required). |

Also: English is mandatory for every venue above (`manuscript/GLOSSARY-en.md` exists as a
starting point).

## C1 — The real theorem is already in the repo, buried in Appendix K (P0, conceptual)

Several results proved between 09-24 and 09-25, all mechanized, fit together into an
**obstruction-and-repair theorem** about learning in coupled attention games:

1. **Frozen slow field.** At every fixed point of F with W_v injective, the myopic slow field
   vanishes identically, so J = 0 for any λ′ (`SlowRuleGameFrozenAtFastEquilibrium.v`).
2. **Why: moment order.** A slow parameter whose ∂α/∂θ is linear in e couples to the first
   moment ⟨e⟩_w, which is exactly what the fast equilibrium zeroes. Second-moment couplings
   survive, with field Cov_w(e)/T (`MomentOrderDecidesTheSlowField.v`). Standard attention
   couples only to the first moment.
3. **Conserved sheet.** With W_v singular, ℓ·(βp+λ′p′) is conserved, so ρ(D_xF) < 1 is
   impossible on the whole space (K.1).
4. **Gauge obstruction.** With factorized rules (W_q, W_k), no stationary point is a myopic
   Nash equilibrium. For d ≥ 2 none is even hyperbolic, because the rotation orbit gives a zero
   eigenvalue (Prop. 23, ⊢).
5. **Repair.** Parametrizing by the gauge invariant A = W_qᵀW_k yields a *certified* instance
   of Theorem 1(i) on F itself (Krawczyk plus interval Cholesky, 200-bit).
6. **Spectral bonus.** On cube keys the first moment is T_ρφ and the second is T_ρD_lφ, both
   diagonal in the Fourier–Walsh basis (Prop. 21(i) + Obs. 16).

Stated as one result: *in two-timescale attention games, the slow learning field sees only
what the fast equilibrium annihilates; non-trivial rule dynamics requires second-moment
coupling, and the gauge redundancy of the (W_q, W_k) factorization destroys hyperbolicity
unless one learns the invariant.* That claim is general, surprising, and checkable, and it
needs no reference to "freedom". The current text carries it as scope caveats ("Y una
advertencia de alcance…", §4.5). It should be the main result.

**Prescription.** Write paper A, "Two-timescale attention games: a first-moment obstruction
and a gauge repair", with:
- Theorem A = items 1+2+3 as a trichotomy. Either the fast layer has no equilibrium (the
  convex-hull condition), or the slow field is frozen, or a conserved sheet blocks contraction.
- Theorem B = item 4 plus the certified repair in item 5.
- Corollary = item 6.

Theorem 1 and the LQ solution (Prop. 9) become tools inside it. Any open problems stay out of
the statements.

## C2 — Prior art a referee will raise immediately (P0; verify identifiers before citing)

**Correction (same day, after verification):** the claim "0 hits" was true of the names below
but missed that **Marcotte, Gribonval & Peyré (2025, arXiv:2506.06194)** —the complete list of
conservation laws for an attention layer— was already in References and in the
supplementary Coq table as "prior art, not a contribution". It just wasn't cited next to
Prop. 23. Identifiers for all items below were then fetched and verified; outcome and per-result
delta in `sources/arte-previo-y-encuadre-libertad-2026-10-08.md`. Original list, as leads:

- **Gauge/rescaling symmetry ⇒ conserved quantities and zero eigenvalues in gradient
  learning**: Du, Hu & Lee (NeurIPS 2018, "layers are automatically balanced"); Kunin et al.
  (ICLR 2021, "Neural Mechanics: symmetry and broken conservation laws"); Saxe et al. (deep
  linear dynamics). Prop. 23 (degree-2 homogeneity, rotation orbit) lives on exactly this
  ground. The novelty has to be stated *against* them: the game setting, the Nash and
  hyperbolicity consequence, and the coupling to a fast attention layer.
- **Attention as an interacting-particle dynamical system**: Geshkovski, Letrouit,
  Polyanskiy & Rigollet, "A mathematical perspective on Transformers" (arXiv 2312.10794).
  This is the current reference point for math-journal work on attention dynamics. Its
  absence will be read as unfamiliarity with the field.
- **Cycles and recurrence in adversarial learning** (the "Red Queen rotacional"):
  Mertikopoulos, Papadimitriou & Piliouras (SODA 2018). Balduzzi is already cited for
  J = S + A; this is the recurrence result next to it.
- **Small-gain theorem** (Zames 1966) is used 20× without citing its origin.

## C3 — The "freedom" framing: keep it as interpretation, not as the claim (P1)

- 1 − γ is a loop-gain margin and ρ(J) = 1 is the standard stability boundary. A math referee
  will say these are renamings. Props. 3 and 4 are a 2×2 eigenvalue exercise and the
  linearization principle. Listing them as contributions (§6.1 items 3–5) **lowers** the
  paper's perceived level.
- The concept does carry weight as a **Perspective**: "agency is a property of the coupling,
  not of the agent", with the non-identifiability-at-constant-effort result (Obs. 2) as its
  sharp core. In the measurement literature that is a real, quotable point, the same shape as
  the open-loop vs closed-loop identification problem. Paper B (Perspective, ~4k words, Nature
  Human Behaviour / NMI) = the definition, Obs. 2 + Prop. 2, the trichotomy
  (Zeno / treadmill / Red Queen), and **one** worked measurement.
- A Nature *research* paper needs that measurement on a real coupled system, with a predicted
  γ̂ sign flip confirmed out of sample. Nothing in the repo is that yet. The γ̂-on-coupled-
  spectrum result (falsifiability arc 09-11) is the closest, and it runs on synthetic games.

## C4 — The cellular-automaton thread is a third, separable paper (P1)

Prop. 1 + Prop. 16 + Prop. 21(i) + Obs. 16 make up a self-contained dictionary: attention at
temperature T on cube keys equals the noise operator T_ρ with ρ = tanh(1/(nT)). The paper
already states that the proof chain does not depend on K. (ii) and (iii) coincide with
Weinberger–Shayevitz, so the novelty is the bridge plus the effective threshold. That fits a
short note (e.g. Discrete Analysis, Electronic J. Combinatorics, or a TCS venue). C1 item 6
links it to paper A as a corollary, without making it a dependency.

## C5 — Structural habits that read as "unfinished" to an outside referee (P1)

- **Ledger in the theorem statements.** Theorem 1's statement carries ~8 lines of parenthetical
  scope (K.7). §6.1 item 1 is one 170-word sentence of ⊢/◐/∅ status. Internally this is the
  project's strength (it is honest). Externally it signals instability. Prescription: state
  theorems cleanly with hypotheses, and put the status in one table, as §6.4 already does.
- **"Eleven open problems" and "11 named failure modes"** belong in a companion
  research-agenda document, not in a submission. Leave at most one open problem, the one
  paper A's results point to.
- **Contributions list mixes levels.** Definitional observations (Obs. 1), textbook facts
  (Props. 3–4), proposals refuted in their own solved case (App. M), and a taxonomy (App. E)
  sit next to genuinely new theorems. A referee calibrates the whole paper on the weakest
  item. Paper A should list only C1.
- **"Fast stability" as a named hypothesis whose global form is false** is a framing debt.
  Under C1 it is no longer a hypothesis to apologize for: the trichotomy *is* the answer
  to "when does fast stability hold" on F.

## C6 — Open mathematics that would raise paper A from "good" to "top" (P2, research)

1. **Generic hyperbolicity in the gauge-invariant parametrization.** The repair has one
   certified instance. A theorem saying that for generic (W_v, regions, T), stationary points
   in A-coordinates are hyperbolic (transversality / Sard) would turn the instance into a
   theorem.
2. **Second-moment slow game.** The minimal repair ⟨e_i, Θe_i⟩ has field Cov_w(e)/T. Is its
   slow game a gradient system (potential) or does it carry rotation (A ≠ 0)? If the
   variance-coupled game is provably *potential*, then "Red Queen rotation requires
   first-moment-blind but second-moment-live coupling" is a sharp structural statement.
3. **Fourier–Walsh diagonalization of the full two-scale Jacobian** on cube keys (C1 item 6
   extended to D_θḡ). That would give a closed-form spectrum, the kind of explicit result a
   top journal values.

---

## Recommended order

1. **Decide** (user): accept the three-paper split A / B / C, or keep one manuscript.
   Everything below depends on it.
2. C2 prior-art fetch (half a day, independent of the decision, and needed by every option).
3. Draft paper A's theorem statements in English, *outside* paper.md (e.g. `sources/paper-A-statements.md`),
   no edits to paper.md without sign-off.
4. C6.1 as the next Coq/interval target if A is chosen.

Not done in this pass: an independent referee simulation from a fresh context (skill step 1).
Worth running on paper A's statements once they exist. Running it on the 84k-word manuscript
would mostly rediscover C5.

---

## Second pass (same day): what the repair actually repairs

### C7 — The A-repair changes the regularizer, not just the coordinates (P0 for paper A)

Prop. 23 is presented as two obstructions with one cure: "learning A = W_qᵀW_k directly is
degree 1, and removes both the gauge kernel and the ray saddle" (K.6, "Qué dice, y qué no").
The algebra says the two obstructions have **different causes**, and only one is the gauge.

1. **Stationary points are balanced.** With μ > 0, ∇θ = (W_kMᵀ + μW_q, W_qM + μW_k) = 0 gives
   μW_qW_qᵀ = −W_kMᵀW_qᵀ and μW_kW_kᵀ = −W_qMW_kᵀ, which are transposes of each other. So
   B = W_qW_qᵀ − W_kW_kᵀ = 0 at **every** stationary point, for any M. That includes the
   indirect term through x*, because everything factors through A. This is the equilibrium
   face of the paper's Ḃ = −2μB.
2. **On the balanced slice, ‖θ‖²/2 = ‖A‖_\*** (the nuclear norm; standard identity, e.g.
   Srebro, Rennie & Jaakkola 2005; **identifier to verify before citing**). So the factorized
   game with weight decay, quotiented by its gauge, is the A-game with penalty **μ‖A‖_\***.
   Its penalty is homogeneous of degree 1 in A. The certified instance uses **μ/2‖A‖²_F**
   (`analysis/certify_theorem1_instance.py`, `gP = … + MU*AP`), which has degree 2.
3. **The ray saddle survives the quotient.** In the nuclear-norm A-game,
   F(sA) = −ln Z(sA) + μs‖A‖_\*. Stationarity along the ray plus convexity of ln Z gives
   d²F/ds² = −Var_w/T² < 0. That is the same sign as Prop. 23(i). Only the Frobenius penalty
   gives the paper's φ′ − φ″.
4. **Measured** (`analysis/gauge_quotient_check.py`, numpy only, on an explicitly constructed
   stationary point, d = 3, rank-one A):

   | Quantity | Value |
   |---|---|
   | ‖g‖ | 3·10⁻¹⁶ |
   | Imbalance | 1·10⁻¹⁶ |
   | ‖θ‖²/2 | 1.5000 |
   | ‖A‖_\* | 1.5000 |
   | Nuclear A-game along the ray | slope 6·10⁻¹⁰, curvature −0.26 |
   | Frobenius A-game along the ray | slope **0.39**: not even stationary there |
   | Zero eigenvalues of Dg | 2, which is the dimension of the O(3) orbit of a rank-one point |

**Consequence.** The certified Theorem 1(i) instance belongs to a *different game* from the
factorized one, not to its quotient. The correct statement has two independent cures:

| Obstruction | Cause | Cure |
|---|---|---|
| Zero eigenvalue (iii) | Gauge orbit O(d) (GL(d) when μ = 0) | Quotient: learn A |
| Ray saddle (i)–(ii) | Valence degree vs. penalty degree | Change the penalty's homogeneity |

The paper's own formula −k(k−2)φ′ − k²φ″ already contains this: it assumes a penalty quadratic
*in the learned parameter*. That makes it a statement about the **pair** (parametrization,
regularizer), not about the parametrization alone.

**Why it matters for publication.** A referee in implicit regularization knows ‖θ‖² ↔ ‖A‖_\*
by heart. Writing "A removes both" invites the reply "you changed the regularizer". Stated
correctly, it becomes a sharper result: *weight decay on a factorized attention game
implements a nuclear-norm penalty, and nuclear-norm-penalized attention games have no myopic
Nash equilibrium. Recovering one requires a super-linear penalty in A.* That is a design
statement practitioners can use.

**Prescription.**
- Fix the sentence in K.6 ("quita a la vez el núcleo de gauge y la silla del rayo") and name the
  penalty in the certified instance as Frobenius on A. This is a correction of mechanism, not
  structure, but it changes a claim, so it needs sign-off.
- Add (1)–(3) to Prop. 23 as (iv): stationary ⇒ balanced, and the quotient is the
  nuclear-norm game with curvature −Var/T². It mechanizes in a few lines, since (1) is a
  transpose and (3) reuses Prop. 23(i)'s φ.
- Open question this exposes: does the **nuclear-norm** A-game admit a Theorem 1(i) instance
  (J positive-stable despite the own-objective saddle, through the indirect term)? Same
  certifier, one-line penalty change. If yes, the factorized game with weight decay has a
  certified stable orbit (normally hyperbolic). If no, the obstruction is about the
  practitioner's game, which is the stronger paper.

**Resolution (same day, after "fix them all").** Done, and the open question answered:
- Prop. 23(iv) added and **mechanized at general d** (`coq/theories/GaugeQuotientBalanced.v`,
  15 Qed, native `coqc` and `check.sh` both exit 0). It covers stationary ⇒ balanced, rank one,
  A ∝ G, ½‖θ‖² = ‖A‖_F, and curvature −Var on the A-ray with a degree-1 penalty. In rank one
  the nuclear norm is the Frobenius norm, so the quotient penalty is stated as μ‖A‖_F, which is
  smooth away from 0.
- **Measured on F with live EMA** (`analysis/regularizer_degree_probe.py`; artifact guarded by
  `tests/test_gauge_quotient.py`):

  | Measurement | Result |
  |---|---|
  | Factorized stationary points: imbalance | All 11 balanced, imbalance ≤ 1·10⁻¹¹ |
  | Points with a zero-rules player | 8 of the 11 (on the kink of ‖A‖_F, set aside) |
  | The other 3: rank one / ½‖θ‖² = ‖A‖_F | Rank one to 4·10⁻¹⁷; norm equality to 1·10⁻¹⁶ |
  | The other 3: stationary for the μ‖A‖_F game | Residual 6·10⁻¹³ |
  | κ₀ of the degree-1 game, 4 distinct points | All < 0, and ≤ −0.95 |
  | Direct multistart on the degree-1 game | 0 instances |
  | Degree-2 game (μ/2‖A‖²_F, for comparison) | 3 instances in 25 points |

  **The repair needs both moves.** Removing the gauge alone leaves no instance in the sample; the
  penalty degree is what produced the three.
- My first run of this probe reported "not rank one, not stationary" at 8 points. That was a
  diagnostic artifact: the rank ratio of a 10⁻²⁴ matrix, and a finite-difference Jacobian across
  the kink of ‖A‖_F at A = 0. Caught because the norm equality held to 10⁻¹⁶ at points that were
  supposedly not rank one, which is impossible.
- Paper: (iv) in the statement with its proof. The mechanism sentence is corrected in K.6, §1.1,
  §6.1 item 3 and §6.2. The §6.4 row names the certified instance's penalty. NUCLEO, the source
  note (with a dated correction), both probes' docstrings and the registries are updated.

### C8 — "Stability modulo the orbit" has a standard name

K.6 says "queda sólo la estabilidad **módulo la órbita**, y ésa se mide". In equivariant
dynamics this is a *relative equilibrium* / *normally hyperbolic manifold of equilibria*.
Normal hyperbolicity gives persistence under perturbation (Fenichel), which is exactly the
robustness Theorem 1 is used for. The equivariant version of Theorem 1, κ₀ computed on the
normal space to the group orbit, is a standard reduction. It would turn the measured statement
into a theorem schema, and make the A-quotient a corollary instead of a trick. **Done (naming
only):** K.6 names it and cites Fenichel (1972), *Indiana Univ. Math. J.* 21(3), 193–226,
doi:10.1512/iumj.1972.21.21017, verified at the publisher. The equivariant Theorem 1 itself is
not written; that is the research item.

### C9 — Unification: one symmetry statement replaces two gauge remarks

K.4's scalar scale gauge (repaired by weight decay) and Prop. 23(iii)'s rotation gauge (not
repaired) are one fact. ker J contains the tangent to the orbit of the symmetry group of the
**regularized** objective: GL(d) at μ = 0, O(d) at μ > 0. O(1) = {±1} is discrete, so the
scalar case has no zero at μ > 0, which is the whole of "d ≥ 2". This is the "simplify by
generalizing" move (deep-review-pass step 5). One statement, one proof (the orbit lies in the
zero set because the zero set is invariant), and "d ≥ 2" turns from a hypothesis into an
output. Verified: the zero-eigenvalue count matches the orbit dimension in the run above,
including the rank-deficient stabilizer case. **Done:** stated in K.6 after Prop. 23(iii). The
rotation part is mechanized; the GL(d) part at μ = 0 is the one-line invariance argument, not
mechanized.

### C10 — Minor, referee-visible

- ~~Appendix K runs K.4, K.1, K.2, K.3, K.5… with an "order note"; renumber.~~ **Withdrawn on
  verification:** STYLE_GUIDE §XIII already measured and decided this. Rotating K.1–K.4 would make
  147 external citations ambiguous (K.3 alone has 101) to delete a three-line note that declares a
  key, so K is deliberately not renumbered. Paper A gets its own numbering when it is extracted.
- K's opening said it is "a technical tool, not the central result". **Done:** rewritten to state
  what K contains (including the obstructions and the certified instance, which the old opening
  predated) without grading it (§IX-bis). Whether K becomes the core of paper A is still the A/B/C
  decision.

---

## Third pass (2026-10-09): one convexity behind the obstructions

### C11 — The "open classification" is closed, but three surfaces still say it is open (P1, §XIX)

`TODOS.md` (2026-09-25, entry 7) settled the moment-order classification with an annihilator
argument. On a fixed region configuration, E_w[e] = 0 ⇒ E_w[g] = 0 for every reachable w holds
iff g is a **homogeneous** linear combination of the coordinates of e. The same entry closed the
"top-4 candidate" downward, as specialist-journal mathematics. Only the homogeneity half was
mechanized (`constant_coupling_never_dies`). Three surfaces still present the question as open:

- `coq/theories/MomentOrderDecidesTheSlowField.v` header: "La CLASIFICACION completa … queda
  ABIERTA".
- `sources/coq-verification-table.md` row: "**∅ la clasificación completa** … pregunta abierta".
- The memory note `moment-order-decides-the-slow-field` (fixed in this pass).

The fix is to close it, not reword it. The necessity direction has a short proof that needs no
linear algebra library, quantifying over configurations:
- One point at 0 gives f(0) = 0.
- Two points e and −s·e give f(−s·e) = −s·f(e), so f is odd and positively homogeneous.
- Three points a, b, −(a+b) with weights ⅓ give additivity.

So f is linear. Mechanizing this turns the row's ∅ into ⊢ and the dichotomy into an iff.

### C12 — One formula covers Prop. 23(i), (iv) and the repair (P0 for paper A; generalizes)

The paper's ray formula −k(k−2)φ′ − k²φ″ fixes the penalty at degree 2 in the learned parameter.
Let the penalty have degree m and the valence degree k, so f(s) = −φ(s^k) + M·s^m. At a ray
stationary point:

  **f″(1) = k(m−k)·φ′ − k²·φ″**,  with φ″ = Var_w > 0 and φ′ = mM/k > 0 when μ > 0.

Checked numerically for (k,m) ∈ {(2,2),(1,1),(1,2),(2,4),(3,2)}, agreeing to 10⁻⁵. It contains:

| Case | k, m | f″(1) | Paper |
|---|---|---|---|
| Factorized + weight decay | 2, 2 | −4·Var | Prop. 23(i) |
| Gauge quotient | 1, 1 | −Var | Prop. 23(iv) |
| A-game with ‖A‖²_F | 1, 2 | φ′ − Var | the repair (K.6) |

**Corollary: m ≤ k forces the saddle; m > k is necessary for a ray minimum.** That makes the
"relative degree" sentence a theorem instead of three computations. It also says something the
paper doesn't yet: **any product of k ≥ 2 learned matrices with ordinary weight decay (m = 2) has
no myopic Nash equilibrium**. So multi-factor or deeper query–key products are covered, not just
(W_q, W_k). And the only weight-decay setting that can rescue Nash is k = 1.

A referee in implicit regularization will recognize the degree bookkeeping. The game-theoretic
reading (Nash existence decided by m vs k) is the new part.

**Prescription:**
- Restate Prop. 23(i) with general (k, m). (iv) and the repair become instances.
- Mechanize f″(1) for general k, m. `ScaleRayNoMyopicNash.v` already has the Gibbs-variance and
  power-rule pieces; the new step is d²/ds² of s^m.
- Measure one k = 3 instance (three-factor rules) on F, so the depth claim is not purely
  analytic.

### C13 — The frozen field and the ray saddle share a cause: −ln Z is concave in the natural parameter (P1, framing)

Every rule parameter of standard attention acts on the logits only through the effective query
η = W_kᵀW_q·p/T, since α_i = ⟨η, e_i⟩. ln Z is convex in η, with ∇_η ln Z = ⟨e⟩_w. Two
consequences:
- **Frozen field.** With W_v injective, the fast equilibrium ⟨e⟩_w = 0 is the global minimizer
  of ln Z in η. The slow field is (∂η/∂θ)ᵀ⟨e⟩_w, so it vanishes by the chain rule.
  `SlowRuleGameFrozenAtFastEquilibrium.v` (17 Qed) is therefore the chain rule at the minimum of
  a convex function, and C11 is its converse.
- **Ray saddle.** The −k²φ″ term in C12 is the same convexity, seen along a ray.

The paper currently presents (a) frozen field, (b) conserved sheet and (c) gauge plus ray saddle
as three obstructions (§6.1 item 3). (a) and the saddle half of (c) are one fact about
log-partition functions. A math referee will find this reading on their own. Stating it first
makes paper A shorter and its claim cleaner: the obstructions come from how the parametrization
and the penalty sit relative to a convex log-partition, not from attention specifics. The second-
moment repair also has a direct reading: a new sufficient statistic, whose mean the fast layer
does not pin.

Check before using: the region set includes the other player's state, which moves with the fast
layer. η-linearity holds per evaluation, but the indirect term through x* (K.6) lies outside the
chain-rule argument. That term is exactly where Prop. 23 says the rescue can happen, so the
reading must say "own-objective", as Prop. 23 does.

**Resolution of C11–C13 (2026-10-09, after "fix them all").**
- **C12 done.** Prop. 23(v) states the law for general k, m. (i), (iv) and the repair are named as
  its instances. The "relative degree" sentence in K.6 now points to (v), and §6.1 item 3 carries
  the depth consequence. Mechanized in `coq/theories/RayDegreeLaw.v` (10 Qed, native `coqc` and
  `check.sh` both exit 0): `ray_degree_law`, `ray_degree_law_forces_the_saddle`, the three
  instances and k = 3 as corollaries. The step from negative curvature to "not a local minimum"
  at general k is the (ii) argument, stated as such and not re-mechanized.
- **k = 3 measured on F** (`analysis/ray_degree_law_probe.py`, guarded by
  `tests/test_ray_degree_law.py`). Rules A = W₁ᵀW₂W₃ with ordinary weight decay; same seeds and
  multistart as the k = 2 probe.

  | Measurement | Result |
  |---|---|
  | Gradient check | 2.7·10⁻¹⁰ |
  | Stationary points / rays | 34 / 56 (12 points have a zero-rules player) |
  | Direct ray curvature vs. law | max deviation 1.3·10⁻¹⁰, all ≤ −μ |
  | Full-J Rayleigh quotient on the ray | positive at 0 of 56 rays (at k = 2 the indirect term rescued one) |
  | κ₀ | < 0 at all 34 points (max ≈ −μ) |
  | Theorem 1(i) instances | 0 |
  | Zero eigenvalues of J | exactly 2 per non-trivial player, the dimension of the O(2)×O(2) gauge orbit |

  At k = 3 the (2−k)μ term keeps the saddle strict even with saturated attention, where at k = 2
  the curvature goes to zero.
- **C11 done.** `coq/theories/MomentOrderClassification.v` (6 Qed, both toolchains) proves the
  converse over configurations of at most three regions. Also in the file:
  `second_moment_does_not_die_everywhere`, which shows the hypothesis is not vacuous. Fixed in
  the same pass: the stale "ABIERTA" header in `MomentOrderDecidesTheSlowField.v`, the ∅ in the
  table row, and the memory note.
- **C13 done.** K.6 has a paragraph titled "Una sola convexidad detrás de dos obstrucciones". It
  presents the effective query q, ln Z convex in q, and the fast equilibrium as its minimum. That
  makes the frozen field the chain rule there, with the converse and the second moment read as a
  new sufficient statistic. The ray saddle is the −k²φ″ term. The paragraph keeps the
  "own-objective" caveat. §6.1 item 3(a) carries the one-line version.
- Counts: 205 theories, and the §6.4 sentence is re-measured. `result-ids.json` is regenerated.
  The loss audit against the pre-edit backup finds 1 candidate: the m = 2 formula, which (v) now
  covers.

---

## Fourth pass (2026-10-09): prior art for (iv), the temperature reading, and a stale ∅

### C14 — The closest prior art for Prop. 23(iv) is not cited (P0 for paper A)

**Kobayashi, Akram & von Oswald (2024), "Weight decay induces low-rank attention layers",
NeurIPS 2024, arXiv:2410.23819** (identifier and abstract fetched from arXiv). Their abstract:
every local minimum of L(ABᵀ) + λ(‖A‖² + ‖B‖²) coincides with a minimum of the nuclear-norm
problem L(ABᵀ) + λ‖ABᵀ‖\*, and the two losses become identical exponentially fast during
training. Their stated motivation is exactly W_Kᵀ W_Q in attention. That is the general-rank
form of Prop. 23(iv)'s "stationary ⇒ balanced, ½‖θ‖² = ‖A‖". The paper cites only Srebro,
Rennie & Jaakkola (2005) for the variational identity. An ML referee will raise Kobayashi et al.
first.

Second lead, for C9 (the symmetry group of the **regularized** objective decides ker J):
**Ziyin (2024), "Symmetry induces structure and constraint of learning", ICML 2024, PMLR 235,
arXiv:2309.16932** (identifier verified). It covers rotation symmetry plus weight decay giving
low rank, and rescaling symmetry giving sparsity.

Neither citation weakens the result, but each moves the novelty. The game reading is still
new: the Nash consequence, the ray curvature, the law for k and m, the hyperbolicity loss and
the certified repair. The balance and nuclear-norm half is theirs, in general rank. Prop. 23(iv)
proves the rank-one case on its own; the rank one comes from a single query.

**Prescription.** Cite both next to (iv) and the gauge remark. State the delta in one sentence
each. Add both to References after re-checking the NeurIPS proceedings entry.

### C15 — The scale ray is inverse temperature; the law is "penalty convexity vs. heat capacity" (P1, sharpens C12)

Along the ray the logits scale as s^k α, so β := s^k is an inverse temperature. Put
g(β) = −ln Z(β α/T) + c·β^{m/k}. A critical point and the sign of the curvature are invariant
under the change s ↦ β, and f″(1) = k²·g″(1), so

  **f″(1) = k² [ (m/k − 1)·φ′ − φ″ ]**,   φ′ = ⟨α⟩_w/T,   φ″ = Var_w(α)/T².

φ″ is the Gibbs variance of the logits, the heat capacity of the softmax up to β².
That gives three consequences:

1. **A sharp criterion instead of "necessary, not sufficient".** The ray minimum is strict iff
   **(m − k)·T·⟨α⟩_w > k·Var_w(α)**. This is an iff, so it replaces 23(v)'s "m > k es necesario
   —no suficiente—" with the exact condition. Checked on 1986 random cases (k ∈ 1..4,
   m ∈ 1..5): the finite-difference f″, the law and the β form agree to 2·10⁻⁶, and the
   criterion matches the sign 1986/1986.
2. **A coordinate-free statement.** A myopic minimum along the ray requires the penalty to be
   **strictly convex in inverse temperature** (m/k > 1), with enough margin to beat the heat
   capacity. Weight decay on k ≥ 2 factors is concave or flat in β, and heat capacity is
   positive, so there is no Nash minimum. This form is the one a physics-literate Nature
   referee will understand without the parametrization bookkeeping.
3. **Frozen field and saddle are the first two cumulants of the logits.**
   ⟨α⟩_w = T⟨q, ⟨e⟩_w⟩, and with W_v injective the fast equilibrium makes this **zero**. Ray
   stationarity needs kφ′ = mc > 0 when μ > 0, so a non-trivial ray-stationary point cannot sit
   at an injective fast equilibrium. The frozen field (κ₁ pinned at 0) and the ray saddle
   (κ₂ > 0) are the first and second cumulants of the same logit distribution. This is
   C13's convexity paragraph made exact along the ray. It is also the moment-order
   classification read as cumulant order.

**Prescription.** Add the iff to 23(v), and its one-line `lra` corollary to `RayDegreeLaw.v`
(`ray_minimum_iff`). Add the β sentence and the cumulant sentence to the "Una sola convexidad"
paragraph. Add one sentence to §6.1 item 3(c).

### C16 — One convex function at both timescales (P2, framing)

Observación 11 already writes the satiated fast step as gradient descent on φ(p) = ln Z(W_q p).
That is the same log-partition C13 uses in q = W_kᵀW_q p/T. So one function does three jobs:
- the satiated fast layer **descends** it (Obs. 11, global convergence by Baillon–Haddad);
- its minimum **freezes** the slow field (K.1);
- its curvature along the ray makes the **saddle** (Prop. 23).

I checked the obvious stronger claim before writing it down and it does **not** hold as stated.
The two-player satiated instance that the paper says satisfies Theorem 1's hypothesis has
**frozen** EMA copies. So step (1) of the freezing chain (the teacher equals the player) fails
there, and its slow field is not zero. The paper's "objetos reducidos" scoping is correct. What
does hold: lifting Obs. 11's hypotheses to F with live EMA lands in K.1's dichotomy. With
d-dimensional regions, W_v = cW_qᵀW_k is invertible and the slow game is frozen. With regions in
more dimensions, W_v has a kernel and the conserved sheet appears. So no hypothesis set in the
paper delivers both full-space fast stability and a live slow game, and only the relative-to-the-
leaf version does (the certified instance). One sentence in the convexity paragraph. No new
result.

### C17 — A ∅ whose stated reason is false: "no compactness in this build" (P1, root cause reachable)

The converse of the convex-hull criterion is listed as ∅ in four places: the paper's
fast-equilibrium row, `sources/coq-verification-table.md`, the header of
`FastEquilibriumNeedsOriginInHull.v` (line 44) and `TODOS.md`. The converse is
0 ∈ int conv{e_i} ⇒ a fast equilibrium exists. The stated reason: it "pide compacidad en R^d,
que este *build* no tiene". But mathcomp-analysis is installed in the project's opam switch.
`normedtype_theory/matrix_normedtype.v` provides `bounded_closed_compact` for `'rV[R]_n`, and
`coq/theories_native/SlowGameStability.v` already builds against mathcomp-analysis. The blocker
is gone. The proof: log-sum-exp is coercive when 0 is interior, so it attains a minimum on a
closed ball, and the gradient there is ⟨e⟩_w = 0. That fits a `theories_native` file. It closes
existence, clause 1 of 3 of fast stability, in both directions.

This is the CLAUDE.md rule in its purest form. The ∅ carries a reason, and the reason is stale.

**Prescription.** Write `coq/theories_native/FastEquilibriumExistsInteriorHull.v` (mathcomp-
analysis, extreme-value theorem on a compact ball, first-order condition). Then turn ◐ into ⊢
on all four surfaces (§XIX). Uniqueness also follows from strict convexity when the regions
affinely span. That would close clause 2 for the injective case, so it is worth stating in the
same file.

### Not raised again

The A/B/C split, the abstract's "Qué es nuevo", promoting the K.1 trichotomy and integrating the
second-moment repair all remain the user's decisions (first and second passes). C6.1–C6.3 and
the equivariant Theorem 1 remain research items.

**Resolution of C14–C17 (2026-10-09, after "fix them all").**
- **C17 done, and it went further than prescribed.**
  `coq/theories_native/FastEquilibriumExistsInteriorHull.v` (22 Qed, 0 Admitted/Axiom/Hypothesis,
  native `coqc` exit 0) proves **existence and uniqueness** of the fast equilibrium's effective
  query, with the regions given, under "a box around 0 consists of convex combinations of the
  regions". mathcomp-analysis supplies only the minimizer (`EVT_min_rV` on a box via
  `rV_compact`). Coercivity uses the sign vector of q, so no sphere compactness is needed. The
  first-order condition needs no derivatives: in the minimum, e^x ≤ 1 + x + 2x² for x ≤ ½.
  Uniqueness needs no strict-convexity lemma: Σ aᵢbᵢ(e^{bᵢ} − 1) = 0 with every term ≥ 0. The
  file also carries corollaries for the Gibbs form and for the state (q = pM, M invertible), and
  a non-vacuity witness. `FastEquilibriumNeedsOriginInHull.v` keeps its non-existence direction,
  and its header now points to the native file. The paper's §6.4 row went ◐ → ⊢ "with the
  regions given". §5's problem text, the supplementary table, TODOS and NUCLEO are updated.
  The scope is stated everywhere: on the coupled map the regions move with the fast layer, and
  joint existence is not this. Global asymptotic stability stays open.
  `tests/test_fast_equilibrium_hull.py` was updated rather than gamed: its old assertion pinned
  "unicidad y estabilidad … siguen abiertas", which is no longer true. It now requires the
  pointer to the native file, the global-stability clause stated as open, and (new test) the
  native file's theorems and scope sentences.
- **C15 done.** `ray_minimum_iff` was added to `RayDegreeLaw.v` (now 11 Qed, both toolchains):
  f″(1) > 0 iff (m−k)·M₁ > k·Var. Prop. 23(v) now states the exact criterion, and its proof
  states the factorization. "Una sola convexidad" carries the inverse-temperature reading (heat
  capacity) and the cumulant reading (⟨α⟩_w = 0 at the injective fast equilibrium, Var > 0 at the
  saddle). §6.1 item 3(c) carries the criterion.
- **C16 done**, as one sentence in the same paragraph. Obs. 11's satiated fast step descends the
  same ln Z. Its hypotheses, lifted to F with live EMA, land in K.1's dichotomy: frozen when the
  regions are d-dimensional, the leaf otherwise.
- **C14 done.** Kobayashi, Akram & von Oswald (2024; NeurIPS proceedings DOI 10.52202/079017-0146
  verified on mlanthology) is cited next to (iv) in K.6 and in §6.1. Ziyin (2024; PMLR 235,
  62847–62866, verified on PMLR) is cited at the symmetry-group remark. Both are in References,
  which were renumbered (168 entries, sequential; no in-text numeric citations exist).
- Counts: 205 WASM theories at 44,387 lines; the native block is 39 theories at 7,603 lines
  (paper, README, CLAUDE.md = AGENTS.md). CLAUDE.md's "35 of 38 native files have no row" was
  already stale; it is re-measured as 30 of 39.

---

## Fifth pass (2026-10-09): what uniqueness buys — the equilibrium is an I-projection

C17 made the fast equilibrium **unique** for a given region configuration. That turns several
known pieces into one structural statement the paper does not yet make. Def. 7 reads P's regions
from E's state only (and E's from p), and that is what makes the structure below work.

### C18 — A player's own rules reach its own equilibrium payoff only through the other player (P0 for paper B, P1 for A)

Assume W_v is injective and the origin is interior to the hull of the regions R_P(E). Then:

1. **The equilibrium attention distribution does not depend on the rules or the temperature.**
   At a fast fixed point ⟨e⟩_w = 0, and the native theorem makes the centroid-zero exponential
   tilt unique. So w* depends only on the regions. Changing W_q, W_k, W_v or T moves only the
   **state** that realizes it (p* = T·N·q* when q = W_kᵀW_q p/T).
2. **The equilibrium free energy is a geometric invariant of the regions.** The identity
   ln Z(q) = H(w_q) + ⟨q, ⟨e⟩_w⟩ holds for every q, so at the equilibrium
   F_P(x*) = −H(w*) = −H_max(R_P(E*)). H_max is the largest entropy of a centroid-zero
   distribution over the regions, by the Gibbs inequality.
3. **The reduced objective of Prop. 6(iii) therefore factors through the opponent:**
   F̄_P(θ) = −H_max(R_P(E*(θ))). With an inert environment (Def. 1, one player), F̄_P is
   **constant**, so the rule game is void myopically *and* far-sightedly, not just frozen. With
   two players, ∂F̄_P/∂θ_P = −∇H_max · ∂R_P/∂E · ∂E*/∂θ_P, which is entirely the loop through E.

Measured on 300 random configurations (d = 2..4, R = d+2..8; `sanov_check.py` in the session
scratchpad, numpy only):
- the equilibrium weights agree to 1·10⁻¹⁶ across 3 random (A, T) per configuration;
- ln Z(q*) − H(w*) agrees to 9·10⁻¹⁶.

**Why it matters.** C3 judged paper B (the Perspective) to have only Obs. 2 as a sharp core.
This is the theorem that its thesis, "agency is a property of the coupling, not of the agent",
was missing. In attention-coupled agents, learning one's own rules cannot change one's own
equilibrium surprise; every bit of leverage over oneself passes through the other's response. It
also says *why* K.1's freezing is not an artifact of the myopic gradient: the far-sighted
gradient is zero too, unless there is a second player.

**Check before using.**
- It holds per fast equilibrium on F with W_v injective, which is K.1's frozen branch. On the
  leaf (W_v singular) the fixed point is ⟨e⟩_w ∈ ker W_v, not 0. The attention distribution is
  then a tilt constrained only modulo ker W_v, so rules matter again. That is exactly why the
  certified instance lives there, and it must be said in the same sentence.
- The decomposition of joint existence on F into a fixed point of
  p ↦ T N_P Q*(R_P(T N_E Q*(R_E(p)))), where Q* is the rule-independent equilibrium map, is the
  natural attack on C17's remaining "existence conjunta". It is a research item: Q* blows up as
  the origin approaches the boundary of the hull.

**Prescription.**
- Mechanize (2) and the max-entropy inequality. Gibbs' inequality is ln x ≤ x − 1, so this fits
  in the WASM block.
- State (1)–(3) as a corollary of the existence/uniqueness row, in K.1 next to the freezing
  theorem.
- Add one sentence to Prop. 6(iii)'s gloss: in the attention instance, the extra term is
  exactly the loop through the opponent.

### C19 — The slow game is a game over priors: the moment-order split is "dual variable vs. reference measure" (P1, unifies C11/C13/C18 and the second-moment repair)

Give the logits a rule-dependent tilt s_i(Θ), e.g. the second-moment coupling ⟨e_i, Θe_i⟩, and
let π_Θ ∝ e^{s(Θ)}. The same fast equilibrium (still ⟨e⟩_w = 0) is the **I-projection** of π_Θ
onto the centroid-zero set (Csiszár 1975, *Ann. Probab.* 3(1):146–158,
doi:10.1214/aop/1176996454, verified):

  F_P(x*) = min_{w : Σwᵢeᵢ = 0} KL(w ‖ π_Θ) − ln Σᵢ e^{sᵢ(Θ)}.

Measured: the identity holds to 9·10⁻¹⁶ on the 300 configurations above. The projection beats
1,500 other centroid-zero distributions in KL with 0 violations.

**Reading.** Rules enter the logits in two ways. They can move the **dual variable** q, the
natural parameter of the constrained statistic e. Every first-moment coupling does only this, so
the equilibrium absorbs it completely: void (C11's classification, C18). Or they can move the
**reference measure** π, which second-moment and other non-linear couplings do. The equilibrium
cannot absorb that, so the slow game is live. That makes the slow game explicit: **each player
learns the prior that is least surprised (in KL) by the constraint the other player imposes.** *[Retracted by C24, seventh pass: true only for normalized priors. With unnormalized tilts the reduced objective is concave and the player inflates its partition function.]*
- It is the second-moment repair's conceptual backbone. That repair is still pending a decision
  on integration; this is the reason to integrate it.
- It is one line from Friston's free-energy reading, which the paper already cites.
- The mathematics (exponential families, I-projection, Sanov duality) is classical. The content
  is the consequence for the game, so a math referee should get it stated that way, with Csiszár
  cited.

**Prescription.**
- Add one paragraph to K.6 after "Una sola convexidad", or to K.1, stating the I-projection form
  and the dual-variable / reference-measure split.
- Mechanize the identity for a general prior in the native file, where the generalization is a
  constant tilt aᵢ ↦ πᵢaᵢ in the existing proof.
- Cite Csiszár.

### C20 — Consistency items found on the way (P2)

- **"Temperature" in the abstract framing.** By C18(1), T does not change the equilibrium
  attention. It rescales where the state sits (p* ∝ T). In a two-player loop that rescaling
  should be what produces Prop. 22's critical temperature (not verified in this pass; Prop. 22's
  game is satiated, with the other player as a region). Worth one sentence where Prop. 22 is
  introduced. Otherwise a reader of C18 will think T_c contradicts it.
- **K.16 (Prop. 6(iii)).** Its proof is generic. The attention-instance sentence from C18(3)
  belongs there, so the reduced-objective remark has an instance in which it is exact.

**Resolution of C18–C20 (2026-10-09, after "fix them all").**
- **C18 and C19 mechanized.** `coq/theories/EquilibriumIsIProjection.v` (16 Qed; `check.sh` and
  native `coqc` exit 0; stdlib only) covers logits sᵢ + ⟨q,eᵢ⟩:
  - `mej_gibbs`: the Gibbs inequality;
  - `equilibrium_lnZ_is_entropy`: ln Z = H(w) + ⟨s⟩_w at the equilibrium;
  - `equilibrium_is_the_I_projection`;
  - `equilibrium_free_energy_is_rule_independent`, which needs no uniqueness, so it is stronger
    than the review asked for;
  - `equilibrium_is_max_entropy`;
  - a non-vacuity witness.

  The native existence/uniqueness file is generalized to a prior (now 24 Qed). Coercivity uses
  m = 1/(1 + Σe^{−s}) ≤ e^{sᵢ}, so it needs no finite minimum.
- **Regenerable numbers.** `analysis/equilibrium_max_entropy_check.py` (artifact
  `artifacts/equilibrium_max_entropy_check.json`, guarded by
  `tests/test_equilibrium_max_entropy.py`) gives:
  - weights identical to 3·10⁻¹⁷ across rules and temperatures;
  - the identity to 3·10⁻¹¹;
  - 0 of 1,495 alternative centroid-zero distributions closer to the prior.

  The scratchpad script cited in the fifth pass used undamped Newton, which diverged on one
  configuration under a different numpy. The committed script uses damped Newton with
  backtracking. Its test runs a smaller case with `write=False`, so it cannot overwrite the
  artifact.
- **Paper.**
  - K.1: new paragraph on what a player attends to at equilibrium and why only the other player
    can change it, with the leaf caveat.
  - K.6: new paragraph on the slow game as a game over priors, citing Csiszár 1975 and Friston
    2010.
  - Prop. 6: the gloss names the loop through the opponent.
  - Prop. 22: the origin's attention is uniform for every T, and T_c is a stability threshold, not
    a change of equilibrium. This also verifies C20's first item by reading: Prop. 22(i) makes the
    origin a fixed point for all T.
  - §6.1 item 3(a): one sentence.
  - §6.4: a new row, and the existence row mentions the prior.
  - Supplementary table: a new row.
  - Csiszár added to References (169 entries, renumbered).
- **Counts.** 206 WASM theories at 44,639 lines; the native block is 39 at 7,648 (paper, README
  including the stale "+ 38 nat" on line 132, CLAUDE.md = AGENTS.md).

---

## Sixth pass (2026-10-10): the free energy is the fast layer's Lyapunov function

The fifth pass settled **where** the fast equilibrium sits: for given regions it is unique, and
its attention is rule-independent. Fast stability has a third clause, **whether the dynamics
gets there** (global asymptotic stability). That clause is still marked open, or false, on five
surfaces:
- the §6.4 existence row ("la estabilidad asintótica global sigue abierta");
- the K.13 table ("Falsa en los subsistemas analizados… sigue abierta");
- the K.10 closing paragraph and §4.5 ("el campo libre queda abierto");
- K.13's own question: "¿para qué familias de V es la parte simétrica de Cov_w(V,C)W_q
  definida negativa en un punto fijo — y cuándo eso se puede promover de local a global?"

This pass answers that question for the family a transformer actually has. Keys and values are
read from the **same** token, so the value channel is linear: Vᵢ = W_v Cᵢ.

### C21 — Fast stability with given regions is decided by one matrix, the QK–OV loop (P0 for paper A; root cause, not a caveat)

**Setup.** Take logits αᵢ = ⟨Mp, eᵢ⟩ with M = W_kᵀW_q/T (K-appendix convention), conduct
b = W_v⟨e⟩_w, and the player's free energy φ(p) := ln Z(Mp). It is convex, ∇φ = Mᵀ⟨e⟩_w, and
its minimizer is the fast equilibrium (fifth pass). Define the **loop matrix**

  K := M W_v = W_kᵀ W_q W_v / T,

an endomorphism of key space. In the language of Elhage et al. (2021), K is the QK circuit
composed with the OV circuit, *closed on itself*.

**Identity (one line, the chain rule).** Along ṗ = b(p):

  φ̇ = ∇φ · b = ⟨e⟩_wᵀ K ⟨e⟩_w.

**Theorem (candidate; regions given, M invertible, origin interior to the hull).**
1. **Dissipative.** If sym K ≺ 0, then φ is a strict global Lyapunov function, and the unique fast
   equilibrium is **globally asymptotically stable** for the ODE: φ is coercive by the
   interior-hull hypothesis, its unique stationary point is the equilibrium, and LaSalle does
   the rest. The same holds for the recursion p ← p + η b at a step bound depending on K and
   R_E alone. That bound comes from eˣ ≤ 1 + x + 2x² on |x| ≤ ½ (already used in the native
   existence file) and ln x ≤ x − 1:
   - φ(p⁺) − φ(p) ≤ η gᵀKg + 2η²‖Kg‖²R_E², with g = ⟨e⟩_w;
   - so φ strictly decreases for η < κ/(2‖K‖²R_E²) (and η ≤ 1/(2‖K‖R_E²)), where
     κ = −λ_max(sym K).

   No cocoercivity and no Opial are needed.
2. **Expansive.** If sym K ≻ 0, φ strictly **increases** along every non-stationary orbit. For the
   recursion this holds for **every** η > 0, by convexity alone: φ(p + Δ) ≥ φ(p) + ∇φ·Δ (Jensen,
   i.e. eˣ ≥ 1 + x). The equilibrium is a complete repeller: no other orbit approaches it.
3. **Sharp converse.** If uᵀKu > 0 for some u, there is a region configuration whose equilibrium
   is **linearly unstable**. Take regions ±a·u plus ±ε eⱼ: the equilibrium is at q = 0, the
   Hessian is H* ≈ (2a²uuᵀ + 2ε²I)/R, and K H* has an eigenvalue ≈ (2a²/R)·uᵀKu > 0.

   Hence **uniform fast stability over all region configurations ⟺ sym K ≺ 0**, up to the
   semidefinite boundary. The *exact* local criterion for one configuration is spec(K H*) in the
   open left half-plane. By C18, H* = Cov_{w*}(e) is a geometric invariant of the regions, so
   the regions and the loop matrix split the local question cleanly.

**Measured** (scratchpad `dissip.py`, numpy, random configurations d = 2..4, R = d+2..8, K with
random negative-definite symmetric part and a random antisymmetric part of comparable size):
- ODE (RK4): φ never increased over 100 trajectories;
- recursion at the bound above: φ never increased;
- converse: the construction gave an unstable eigenvalue for every one of 300 random K that had a
  positive symmetric direction (0 exceptions).

10 of the 100 ODE runs were not yet within 10⁻⁵ at t = 200. These are slow runs (small Hessian
eigenvalue), not failures, since φ is monotone throughout.

**What it reorganizes.**
- **Observation 11** is the ray W_v = c·W_qᵀ (c < 0) inside the open cone sym K ≺ 0, where b
  happens to be an exact gradient. The conclusion needs only *dissipativity*, not the gradient
  structure.
- **Observation 7** case B (B < 0) and case A are the d = 1 instances of items 1 and 2.
- The **"V = C: never an attractor"** row is item 2 with K = W_kᵀW_q ⪰ 0.
- Obs. 8's open ball of instability lives in the *non-linear* value family (V_± free, A ≠ 0),
  which stays outside this theorem. The paper should say "free field" for that family only.
- **K.10's self-criticism is answered.** K.10 says the best-behaved regime is exactly the one
  where virtue and condition collapse ("la distinción entre virtud y condición **colapsa**"), so
  its good behaviour cannot be cited as evidence. Under C21 the good regime is an **open cone**
  in which W_v and W_q stay independent; only their loop has to be dissipative. That sentence has
  to change, because it now understates the result.

**Prior art a referee will raise.** Geshkovski, Letrouit, Polyanskiy & Rigollet study
self-attention as an interacting particle system:
- *The emergence of clusters in self-attention dynamics*, NeurIPS 2023, arXiv:2305.05465
  (verified);
- the survey *A mathematical perspective on Transformers*, arXiv:2312.10794 (verified; the
  journal volume is still to be confirmed before citing it).

Their long-time behaviour is decided by the spectrum of the value matrix, and a gradient-flow
structure appears under symmetry assumptions. C21 is the one-query, fixed-key, unnormalized
analogue. Its contribution is that **dissipativity of the QK–OV loop suffices without
symmetry**, with a sharp converse. Cite them and say exactly that.

**Prescription.**
- **WASM, stdlib only.** Mechanize the one-step identity and both one-step inequalities for
  logits sᵢ + ⟨q, eᵢ⟩ in general d, keeping the prior as in `EquilibriumIsIProjection.v`:
  - **descent**: φ(q + ηKg) ≤ φ(q) + η gᵀKg + 2η²⟨(Kg·e)²⟩_w when |ηKg·eᵢ| ≤ ½;
  - **ascent, any step**: φ(q + δ) ≥ φ(q) + δ·⟨e⟩_w.
- **Native, mathcomp-analysis.** Mechanize the convergence (bounded sublevel sets + a unique
  stationary point ⇒ convergence), reusing the compactness from the existence file.
- **Paper.**
  - State C21 as a proposition in K.13.
  - Add a row to the "Un solo criterio, cinco instancias" table: *canal lineal Vᵢ = W_vCᵢ — sym
    K ≺ 0 — global*. It subsumes the Observation 11 row.
  - Rewrite the K.13 open question to cover only non-linear value families.
  - Fix K.10's "colapsa" sentence, the §6.4 existence row ("la estabilidad asintótica global
    sigue abierta" → closed for given regions, linear channel), and §4.5 / K.10 "el campo
    libre queda abierto".
- **Empirical hook (optional).** Measure the inertia of sym(W_Kᵀ W_Q W_O W_V) on LifeGPT's 96
  heads. The paper already reports that the symmetric part of their covariance is indefinite.

### C22 — The EMA teacher does not break it: player plus teacher have a joint free-energy Lyapunov function (P0 for paper A)

With the self-distillation anchor of §2.2 and regions given, the continuous-time dynamics is
ṗ = λ′(p′ − p) + b(p), ṗ′ = β(p − p′). Take

  V(p, p′) := φ(p) + (λ′/β) φ(p′).

Then

  V̇ = gᵀKg + λ′∇φ(p)·(p′ − p) + λ′∇φ(p′)·(p − p′)
     = gᵀKg − λ′ (p − p′)·(∇φ(p) − ∇φ(p′))  ≤ 0,

because ∇φ is monotone (φ is convex). Equality holds only at g = 0 and p = p′, by strict
convexity. V is coercive, so **(p*, p*) is globally asymptotically stable for every λ′ ≥ 0 and
β > 0 whenever sym K ≺ 0**.

The paper currently says this cannot be had by contraction: unfreezing the EMA copies "no se
resuelve en norma del máximo ni en su variante ponderada… la unicidad pasa a decidirse por los
ceros de la conducta". That is right about norms. C22 is a Lyapunov function, not a norm, and it
closes the question for one player. The linearization agrees with a closed form: with
B = W_vH*M and X = MᵀH*M (so XB + BᵀX = MᵀH*(K + Kᵀ)H*M ≺ 0), the block
P = diag(X, (λ′/β)X) gives a quadratic form of PJ + JᵀP at (x, y) equal to
xᵀ(XB + BᵀX)x − 2λ′(x − y)ᵀX(x − y) < 0 for (x, y) ≠ 0.

**Measured.**
- Linearizations: 0 of 2000 random linearizations unstable (λ′ ∈ [0, 3], β ∈ [0.01, 1]).
- Nonlinear ODE (60 trajectories): V never increased.
- Slow runs: 9 were not yet within 10⁻⁴ at t = 500, the worst at distance 23 (small β and a
  near-flat Hessian). Integrated to t = 5500, all 9 reach the equilibrium to ≤ 3·10⁻¹⁴, with V
  still monotone. The convergence is slow, not a failure.

**Scope, to state in the same sentence.**
- This is one player against given regions, with η absorbed into W_v.
- The coupled map F, where the regions are the other player's state, is not covered. The
  measured two-player satiated multistability shows that no such global statement can hold
  there without further conditions.
- The natural next attack is whether V_P + V_E, plus a cross term, is a Lyapunov function under
  a small-gain condition on ∂R_P/∂E. That is a research item.
- The recursion with EMA in discrete time needs its own step bound, which is not done.

**Prescription.** Mechanize the one-line V̇ identity and the monotonicity inequality in WASM.
Then state C22 as a corollary of C21 in K.13, and update:
- the K.13 table row ("Ninguna clausura… analiza el mapa acoplado completo con las copias EMA
  vivas" — still true for F; now false for the single-player block);
- the Definición 7 row in §6.4.

### C23 — One function, three clauses (P1, framing for paper A's Theorem A)

After C17–C22, all three clauses of fast stability for given regions are statements about the
**same convex function** φ = ln Z:
- **existence**: φ is coercive ⟺ the origin is interior to the hull;
- **uniqueness**: φ is strictly convex;
- **global attraction**: φ is a Lyapunov function ⟺ the QK–OV loop is dissipative.

The slow game is then frozen at its minimizer (C11/C18), and the second moment, i.e. the prior,
is what moves it (C19).

This is the clean version of C16's "one convex function at both timescales". It is also what a
math referee will recognise as a theorem rather than a list:
- the fast layer is a **non-gradient but dissipative flow on a log-partition function**;
- every positive result in the paper is an instance of it;
- every negative result is either the expansive side, a non-linear value family, or the coupling
  through the other player.

Paper A's Theorem A (C1) should open with this, and the trichotomy should follow from it.

**Resolution of C21–C23 (2026-10-10, after "fix them all").**
- **Mechanized.** `coq/theories/FreeEnergyIsFastLyapunov.v`: 20 Qed, stdlib only, reusing
  `EquilibriumIsIProjection.v`; `check.sh` and native `coqc` exit 0. It covers logits
  sᵢ + ⟨q, eᵢ⟩ in general d and R:
  - `fel_ascent`: convexity without derivatives;
  - `fel_descent`: the one-step bound, via `fel_exp_upper` (eˣ ≤ 1 + x + 2x² for x ≤ ½, from
    e^{−x} ≥ 1 − x);
  - `fel_centroid_monotone` and `fel_equilibrium_is_global_min`;
  - `fel_dissipative_step` and `fel_expansive_step`;
  - `fel_expansive_orbit_never_descends`, which holds for every step;
  - `fel_dissipation_budget`;
  - `fel_ema_lyapunov` and `fel_ema_dissipates`, the C22 identity and its sign;
  - `fel_pullback_monotone` and `fel_pm_witness`.

  Marked ◐. Two things are not mechanized: the limit step (finite budget ⇒ g → 0 ⇒ p → p*,
  which needs compactness and should go to the native block) and the converse (iii).
- **Regenerable numbers.** `analysis/fast_lyapunov_check.py`, artifact
  `artifacts/fast_lyapunov_check.json`, test `tests/test_fast_lyapunov.py` (with
  `write=False`). Results:
  - φ increased 0 times in 60 ODE runs and 0 times in 60 recursions;
  - 0 of 57 converse constructions lacked an unstable eigenvalue;
  - 0 EMA linearizations were unstable;
  - V increased 0 times in 60 EMA runs.

  The artifact's `max_relative_distance_at_end_of_ode` (0.74) records the slow cases; their
  convergence was checked to t = 5500 in the sixth pass.
- **Paper.**
  - **Proposition 24** in K.13 with its proof, including what it reorganizes and the
    Geshkovski et al. comparison; its anchor was generated and the registry is at 65 results.
  - Row "Proposición 24" added to the "seis instancias" table.
  - K.13's open question is restricted to non-linear value families.
  - K.10: a fourth regime and a fourth table row; the "colapsa" paragraph is rewritten, since
    the cone is open.
  - §1.1, §4.5 (summary and blockquote), and Observación 11's scope.
  - K.13 hypothesis table.
  - §6.1 3(b): one sentence.
  - Appendix N 1(b).
  - §6.4: the existence row, a new Prop. 24 row, and the Definición 7 row (the Lyapunov
    function that is not a norm).
  - References: Geshkovski et al. 2023 (NeurIPS, arXiv:2305.05465), now 170 entries. The
    Bulletin AMS survey is **not** cited until its volume is verified.
- **Supplementary.** Verification-table row plus the existence-row sentence; TEST_SUMMARY row;
  NUCLEO; TODOS (five pending items, listed there).
- **Counts.** 207 WASM theories at 44,966 lines (paper, README, CLAUDE.md = AGENTS.md).
- **Checks.** The loss audit flags only the deliberately rewritten open-question sentence and
  reference-renumbering fragments. 74 guard tests pass.

---

## Seventh pass (2026-10-10): the reduced slow objective is concave, and that corrects C19

Prop. 24 closed the fast layer for one player against given regions. This pass asks what that
player's **equilibrium-reduced** objective looks like as a function of its rules. The answer
corrects a sentence that the fifth pass put into K.6.

### C24 — The equilibrium free energy is concave in the prior; second-moment rules run away without a penalty (P0; corrects C19's text in K.6)

Let rules enter the logits through an affine tilt s(Θ), as in C19, and let
L(Θ) := min_q ln Z(q; Θ), so that F_P(x*) = −L(Θ) (C18/C19).
- **Convexity.** ln Z is jointly convex in (q, Θ): it is log-sum-exp of an affine map.
  Partial minimization preserves convexity (Boyd & Vandenberghe, *Convex Optimization*,
  §3.2.5). So **L is convex in Θ, and the player's reduced objective −L is concave.**
- **Gradient.** By the envelope theorem, ∇_Θ L = ⟨∂s/∂Θ⟩_{w*}. For first-moment rules this is
  0 (C18: they are absorbed). For the minimal second-moment coupling sᵢ = ⟨eᵢ, Θeᵢ⟩ it is
  ∇_Θ L = ⟨eeᵀ⟩_{w*} = Cov_{w*}(e) ≻ 0, since the centroid is zero.
- **Runaway.** That gradient **never vanishes**:
  tr ∇L = ⟨‖e‖²⟩_{w*} ≥ c := min over centroid-zero v of ⟨‖e‖²⟩_v > 0, for regions away from
  the origin. So gradient descent on F_P = −L has tr Θ_t ≥ tr Θ_0 + ηct. A player with
  second-moment rules and no penalty has **no slow equilibrium at all**. Its prior inflates
  without bound, and its equilibrium attention sharpens onto the extreme regions that can
  still balance the centroid.
- **What it corrects.** K.6 (fifth pass) says: "cada jugador aprende el *prior* menos
  sorprendido, en KL, por la restricción que le impone el otro". In
  F = min KL(v‖π_Θ) − ln Σe^{s(Θ)}, the normalizer term dominates. Minimizing F is
  **inflating the partition function**, not approaching the constraint in KL. The KL reading
  is exact only for **normalized** priors (Σe^{sᵢ} = 1 fixed). There the optimum is any prior
  already centered (KL = 0). The C19 split between the dual variable and the reference
  measure stands. The "least-surprised prior" gloss does not, and by §XIX it must be retracted
  where it was written: K.6, NUCLEO, and the review's own C19.
- **The repair is the ray-degree law, globally.** Add weight decay μ‖Θ‖²_F. Then
  ∇²L ⪯ ∇²_ΘΘ ln Z at fixed q* (a Schur complement) = Cov_{w*}(vec eeᵀ) ⪯ R_E⁴ I, so for
  **2μ > R_E⁴** the regularized objective −L + μ‖Θ‖² is strongly convex. It has a **unique
  global** slow equilibrium, the self-consistent covariance Θ* = Cov_{w*(Θ*)}(e)/(2μ), and
  gradient descent converges to it.

  This is Prop. 23(v) with k = 1 (the tilt is linear in Θ) and m = 2 (weight decay), so
  m > k. It now holds for the equilibrium-reduced objective and globally, not along a
  pre-equilibrium ray.

**Measured** (scratchpad `reduced.py`, `runaway.py`, numpy):
- convexity of L: 0 negative second differences on 400 random lines;
- envelope gradient against finite differences: 6·10⁻¹⁰;
- no penalty: tr Θ grew in 30/30 runs and the attention entropy fell (e.g. 0.97 of
  ln 5 = 1.61);
- μ = 0.6 R_E⁴: the same limit from 3 random starts in 30/30 cases.

**Prescription.**
- K.6: replace the "least-surprised prior" sentence with the concavity / runaway /
  weight-decay statement, and keep Csiszár for the normalized case.
- Add it as a part of Prop. 23, (vi), or as a corollary of Prop. 24, because it is the slow
  twin of Prop. 24's fast statement.
- Mechanize, stdlib-friendly:
  - the envelope identity at the centroid-zero point, which is algebraic given the first-order
    condition;
  - the runaway bound tr ∇L ≥ c, which needs only centroid zero and ‖eᵢ‖ ≥ r > 0;
  - the convexity of L, which needs the joint-convexity inequality of `fel_ascent` in (q, Θ)
    plus minimization.

  The weight-decay threshold needs a Hessian bound: native block or prose.
- Commit the check as an `analysis/` script with a test, as before.
- Update NUCLEO (its "juego sobre priors" line) and the memory entry.

### C25 — Prop. 24 is a monotone-operator equilibrium result for attention; cite the DEQ line and say what is new (P1, prior art and application)

A referee from ML will read Prop. 24 as a statement about **weight-tied (looped) attention**,
q ← q + ηK∇ ln Z(q) over a fixed context, i.e. a deep-equilibrium layer. Relevant work:
- **Bai, Kolter & Koltun**, *Deep Equilibrium Models*, NeurIPS 2019, arXiv:1909.01377
  (verified). It covers equilibrium transformers, without convergence guarantees.
- **Winston & Kolter**, *Monotone operator equilibrium networks*, NeurIPS 2020,
  arXiv:2006.08591 (verified). It guarantees a unique equilibrium and convergence by
  parametrizing the linear operator so the layer stays strongly monotone: negative-definite
  symmetric part plus a free antisymmetric part. That is **exactly the shape of the
  dissipative cone** K = −S + (A − Aᵀ) of Prop. 24.

**What is new**, stated carefully:
- monDEQ handles ReLU-type nonlinearities through operator splitting;
- Prop. 24 handles the **softmax** nonlinearity with a different certificate, the log-partition
  function as a Lyapunov function;
- it gives a **sharp converse** over contexts (iii), which monDEQ does not state;
- it survives an EMA anchor (iv).

**Design consequence, testable.** Parametrize the QK–OV loop of a looped head as
K = −(BᵀB + εI) + (C − Cᵀ). Its iteration over any context with the origin interior to the
key hull then converges to a unique fixed point, at an explicit step size. An unconstrained head
has no such guarantee, and by (iii) some context breaks it whenever sym K has a positive
direction.

**Prescription.**
- One paragraph in Prop. 24's "Lo que reorganiza", citing both papers.
- Optional experiment (`analysis/`): a looped single head, dissipative vs. unconstrained K,
  on random contexts, reporting convergence rate and failure fraction.
- Empirical hook for the Nature framing: the inertia of sym(W_Kᵀ W_Q W_O W_V) across LifeGPT's
  96 heads (TODOS item 4). It is cheap once the checkpoint is local, which it is now.

### C26 — Theorem A in one sentence: fast descent on ln Z, slow ascent on its partial minimum (P1, framing; extends C23)

With C24, the "one convex function" framing (C16 → C23) covers **both** timescales and every
obstruction in Appendix K.

| Layer | Object | Convexity statement | Consequence |
|---|---|---|---|
| Fast | ln Z(q) | convex in q; coercive ⟺ origin interior | existence, uniqueness |
| Fast | ln Z along ṗ = W_v⟨e⟩ | φ̇ = gᵀKg | global attraction ⟺ dissipative loop (Prop. 24) |
| Slow, first moment | L(Θ) = min_q ln Z | constant in q-moving rules | frozen (K.1, C18) |
| Slow, second moment | L(Θ) | convex, ∇L = Cov ≻ 0 | runaway; repaired iff the penalty out-curves it (C24) |
| Slow, scale ray | ln Z along β = s^k | φ″ ≥ 0 (heat capacity) | ray saddle; repaired iff m > k (Prop. 23(v)) |

Read as one theorem: *a two-timescale attention game is gradient descent on a log-partition
function at the fast scale (when the QK–OV loop is dissipative) and gradient ascent on its
partial minimum at the slow scale. Every slow obstruction is that partial minimum being either
flat or convex, and every repair is a penalty that out-curves it.*

That is the statement paper A should lead with, ahead of C1's trichotomy, which becomes its
corollary list. It needs no mention of "freedom", and every row is ⊢ or will be after C24.

**Resolution of C24–C26 (2026-10-10, after "fix them all").**
- **Mechanized.** `coq/theories/ReducedSlowObjectiveIsConvex.v`: 12 Qed, stdlib only, reusing
  `EquilibriumIsIProjection.v` and `FreeEnergyIsFastLyapunov.v`; `check.sh` and native `coqc`
  exit 0. It proves:
  - `rso_joint_ascent` and `rso_joint_descent`: ln Z is jointly convex in (q, s);
  - `rso_subgradient`: equilibrium attention is a subgradient of L, i.e. the envelope without
    derivatives;
  - `rso_convex`, `rso_upper`, `rso_runaway`;
  - `rso_second_moment_runaway`: Θ ↦ Θ + tI raises L by at least tr, so without a penalty no Θ
    is a local minimum;
  - `rso_pm_witness`.

  Marked ◐. The weight-decay threshold 2μ > R_e⁴ is numerical only; it needs the Schur-complement
  Hessian bound, which belongs in the native block.
- **Regenerable numbers.** `analysis/reduced_slow_objective_check.py` (artifact
  `artifacts/reduced_slow_objective_check.json`, test `tests/test_reduced_slow_objective.py`)
  gives:
  - 0 negative second differences of L on 400 lines;
  - the envelope gradient to 2.6·10⁻⁹;
  - runaway in 30/30 games without a penalty, with the attention entropy down to 0.43 of the
    maximum;
  - a unique limit in 30/30 games with μ = 0.6 R_e⁴.
- **Paper.**
  - Proposition 23(vi), with its proof.
  - **The K.6 retraction**: "least-surprised prior" replaced by concavity, partition-function
    inflation and the threshold, with the KL reading kept for normalized priors.
  - Prop. 24's discussion: the deep-equilibrium paragraph, Bai–Kolter–Koltun 2019 and
    Winston–Kolter 2020 (both verified), and the dissipative parametrization
    K = −(BᵀB + εI) + (C − Cᵀ).
  - K.12 opens with "Una función, dos escalas", the five-row table from C26.
  - §6.4: the Prop. 23 row is reworded, and there is a new row for (vi).
  - References: 172 entries.
- **§XIX retraction reach.** K.6, NUCLEO and this review's C19, which carries an inline retraction
  note. The memory entry is updated.
- **Supplementary.** Verification-table row; TEST_SUMMARY row; TODOS (the pending threshold
  mechanization, the looped-head experiment, LifeGPT inertia).
- **Counts.** 208 WASM theories at 45,204 lines.
- **Checks.** The loss audit flags only reference-renumbering fragments. 73 guard tests pass.

---

## Eighth pass (2026-10-10): the coupled fast map has a free energy too

Passes six and seven closed the fast layer for **one** player against given regions (Prop. 24)
and its slow twin (Prop. 23(vi)). Every surface still says the same thing about the **coupled**
map F, where each player's regions include the other player's state: "sigue abierta, y es falsa
en los subsistemas analizados" (§6.4 existence row, K.13 table, K.12, Appendix N 1(b)). Prop. 24's
own row ends with "el mapa acoplado no está cubierto", and C22 named the attack: "whether V_P +
V_E, plus a cross term, is a Lyapunov function". The answer is a different function, not a sum.

### C27 — Reciprocal mutual attention is a dissipative flow on ONE joint partition function (P0 for paper A; root cause of a "sigue abierta")

**Setup** (the paper's own two-player instance, §2.2/K.13: each player reads the other as one more
region). P has bank c_i and logits pᵀMc_i plus the encounter pᵀMe; E has bank d_j and logits
eᵀNd_j plus eᵀNp. Conducts ṗ = W_P ḡ_P, ė = W_E ḡ_E, with ḡ the attention centroid over the
player's regions (bank ∪ {other}). Call the coupling **reciprocal** when both players score the
encounter with the same number, N = Mᵀ: E's QK circuit is P's transposed. The satiated instance
of K.13 (W_q = W_k = I, T = 1, V = −C; `delay_general_softmax.py`) is reciprocal.

**The function.** Count every region once, the encounter once:

  Φ(p, e) := ln( Σ_i e^{pᵀMc_i} + Σ_j e^{eᵀMᵀd_j} + e^{pᵀMe} ) = ln Z,

the log-partition function of the **union** of both repertoires plus the encounter. With
Z_P, Z_E each player's own partition function (its bank plus the encounter),

  ∂_pΦ = (Z_P/Z) · M ḡ_P,   ∂_eΦ = (Z_E/Z) · Mᵀ ḡ_E,

so along the coupled flow

  Φ̇ = (Z_P/Z) ḡ_Pᵀ K_P ḡ_P + (Z_E/Z) ḡ_Eᵀ K_E ḡ_E,   K_P = MᵀW_P,  K_E = M W_E.

Each player's own loop matrix (Prop. 24) appears, weighted by the share of the joint partition
function that player owns. Nothing else enters: the cross terms cancel because the encounter is
one logit seen from both sides.

**Theorem (candidate).** Reciprocal coupling, M invertible, origin interior to both banks' hulls.
1. **Global convergence.** If both loops are dissipative, Φ strictly decreases off equilibria.
   Φ ≥ max_i pᵀMc_i ≥ r_P σ_min(M)‖p‖, and likewise for e, so Φ is coercive. Every orbit is
   bounded, and its ω-limit set consists of equilibria (LaSalle). **The coupled fast game has no
   periodic orbits and no chaos.** With Φ real-analytic and the angle condition, which holds on a
   sublevel set, Łojasiewicz upgrades this to convergence of every orbit to **one** equilibrium
   (Absil, Mahony & Andrews 2005, SIAM J. Optim. 16:531–547, doi:10.1137/040605266, verified).
2. **Not uniqueness.** The encounter logit pᵀMe is bilinear, so Φ is convex in p and in e
   separately but **not jointly**. Several local minima are allowed, and they are the measured
   multistability (7/24). Global convergence holds; global uniqueness fails, for one identified
   reason.
3. **Satiated ray.** If K_P and K_E are symmetric negative definite (Obs. 11's ray, and the
   K.13 instance), the field is −P(x)∇Φ with P(x) ≻ 0 block-diagonal. At every equilibrium,
   J = −P H with H = ∇²Φ, which is similar to −P^{1/2} H P^{1/2}. **The spectrum is real**, and an
   equilibrium is stable iff it is a nondegenerate local minimum of Φ.
4. **Non-reciprocity is what rotates.** With N ≠ Mᵀ there is no joint Φ, and complex spectra
   appear. Pursuit–evasion, where E scores the encounter with the opposite sign, linearizes at the
   symmetric point to −[[H_P, (g/N)I], [−(g/N)I, H_E]], with eigenvalues −h ± i g/N. That is the
   fast-scale mirror of K.8's split J = S_J + A: the reciprocal part is a potential, and the
   non-reciprocal part is the Red Queen.

**Measured** (scratchpad `joint.py`, `joint_id.py`, `recip.py`, `recip2.py`):
- **The identity.** ∇_pφ_P = (Z/Z_P)∂_pΦ with analytic gradients holds to 8.9·10⁻¹⁵ on 1200
  random states of the 24 K.13 instances.
- **Φ along orbits, satiated instance.** Φ never increased:
  - along 288 RK4 trajectories;
  - along 288 runs of **the paper's own map** at η = 0.05, 40,000 steps each, which is the discrete
    map and not only the ODE.
- **Equilibria.** 31 equilibria were found, each with an exactly real spectrum (max |Im| = 0).
  Stable ⟺ H ≻ 0 held in 31/31.
- **Multistability.** The 7/24 multistable instances were reproduced exactly, as several local
  minima of Φ.
- **General reciprocal coupling** (random M, random dissipative K_P, K_E with antisymmetric
  parts): Φ never increased in 80/80 runs. The 26 runs not yet converged at t = 200 were
  re-integrated to t = 4200 and all reach an equilibrium, with worst residual 6·10⁻¹³: slow, not
  failing, as in Prop. 24.
- **Pursuit–evasion.** With satiated banks and the encounter scored +g by P and −g by E, the
  equilibrium has a complex spectrum in 40/40 draws (min |Im| = 0.06). These are damped spirals,
  not cycles: no persistent oscillation in 40 runs. Non-reciprocity is necessary for rotation; a
  sustained cycle needs a destabilizing loop on top of it.

**Prior art a referee will raise.**
- **Cohen & Grossberg** (1983), IEEE Trans. SMC 13(5):815–826, doi:10.1109/TSMC.1983.6313075
  (verified), and **Hopfield** (1984), PNAS 81:3088–3092, doi:10.1073/pnas.81.10.3088 (verified):
  symmetric couplings plus positive amplification give an energy function, hence convergence and
  multistability. C27 is the softmax-attention, two-agent analogue. Here the "amplification" is
  the partition-function share Z/Z_P, and "symmetric coupling" is reciprocity of the encounter
  logit.
- **Fruchart, Hanai, Littlewood & Vitelli**, *Non-reciprocal phase transitions*, Nature
  592:363–369 (2021), doi:10.1038/s41586-021-03375-9 (verified): non-reciprocal interactions turn
  static order into time-dependent phases. That is item 4. **This is the Nature-facing sentence
  of the whole project:** *two agents attending to each other converge whenever their attention
  is reciprocal; they may settle in different places, but they cannot cycle; cycling requires
  non-reciprocal attention.*
- Ramsauer et al. (2020), already cited: the one-player energy. C27 is the two-player energy.

**What it reorganizes.**
- The §6.4 existence row, the K.13 table and K.12 say the coupled fast layer "sigue abierta, y
  es falsa en los subsistemas analizados". It is now: **global convergence ⊢-candidate on the
  reciprocal family; global uniqueness false, by non-convexity of the encounter.** "Falsa"
  described uniqueness, not convergence, and the two were not separated.
- C23's list of negative results ("the expansive side, a non-linear value family, or the
  coupling through the other player") sharpens. Coupling through the other player costs
  **uniqueness only**. Rotation needs non-reciprocity.

**Prescription.**
- **Paper.** Proposition 25 in K.13, after Prop. 24, with proof (four lines: the identity, the
  sum, coercivity, LaSalle). Rewrite the coupled-map clauses on the surfaces above. Add a row to
  "Una función, dos escalas" (fast, two players: Φ of the union; dissipative ⇒ convergence;
  bilinear encounter ⇒ multistability). Add the Nature sentence to §1.1. Add the references:
  Cohen–Grossberg, Hopfield, Fruchart et al. and Absil et al.
- **WASM, stdlib.** Mechanize:
  - the partition identity Z = Z_P + Z_E − e^{enc};
  - the gradient identities in general d, R, with the scores as in `FreeEnergyIsFastLyapunov.v`;
  - the Φ̇ identity and its sign;
  - coercivity Φ ≥ max logit;
  - a one-step descent bound for the map on a sublevel set. The encounter's bilinear increment
    ΔpᵀMΔe makes the step bound depend on Φ(x₀), which is the natural statement.
- **Regenerable.** `analysis/coupled_free_energy_check.py` plus a test, with the identity, Φ
  along the paper's map, real spectra and stable ⟺ H ≻ 0.

### C28 — κ is a gauge: three measured hypotheses of K.13 become consequences of C27 (P0; turns "measured" into ⊢-candidate)

K.13 treats the asymmetry of the satiated game's Jacobian as a small perturbation:
- "κ < 1 % de L en las 24 instancias", a Baillon–Haddad perturbed bound;
- "ρ + κ < 1 al 99 % del umbral", a measured hypothesis that the native delay theorem then
  consumes;
- `EmaSymmetricBlocksSafe.v` says of itself: *"its blocks are only nearly symmetric (κ ~ 1 %), so
  this theorem covers the symmetric idealization, not the instance itself."*

The paper even derives the asymmetry exactly, ½(w_e^P − w_p^E)(I + epᵀ). By C27 that is
**exactly** the preconditioner P = diag((Z/Z_P)I, (Z/Z_E)I) acting on the symmetric Hessian:
(Z/Z_P − Z/Z_E)·(X/Z)(I + epᵀ) with X = e^{⟨p,e⟩} reproduces the paper's formula term by term.

A block-diagonal similarity S = P(x*)^{1/2} preserves the own/cross block structure, and so the
delay structure and the EMA-copy structure. It makes the own blocks P^{1/2}H_diag P^{1/2} and the
cross block P^{1/2}H_off P^{1/2} **exactly symmetric**. This is the paper's own Prop. 7(iii-bis),
the change of units that symmetrizes J iff the coupling signs agree, in block form. Here the
"signs" are partition-function shares, positive by construction, so the satiated game always sits
on the symmetrizable side of the sign axis. Consequences, at every equilibrium of the satiated
game:
1. **Real spectrum; crossings only at ±1.** "El modo que cruza es siempre el de volteo
   λ = −1, no un par complejo" goes from a measurement to a consequence.
2. **The threshold, exactly.** η₀ = 2/λ_max(P^{1/2}HP^{1/2}). Measured against the bisected
   threshold on the 24 instances: relative error 9·10⁻¹³. The paper says "η₀ es 2β a 10 %".
3. **Delay never destabilizes, for every k: theorem, not hypothesis.** `DelaySymmetricBlocksSafe.v`
   (native) applies to the rescaled blocks. Its hypotheses (numerical range of A ± B in (−1, 1))
   reduce to k = 0 Schur stability, because A − B = S(A + B)S with S = diag(I, −I) in the
   symmetric coordinates. The measured "ρ + κ < 1" is no longer needed: in the right units κ = 0
   (measured: raw asymmetry 9.6·10⁻³ → 2.7·10⁻¹¹ after rescaling, across the 24 instances).
4. **EMA reading, for every τ: same.** `EmaSymmetricBlocksSafe.v` now covers the instance and
   not only the idealization; the 144/144 becomes its corollary.
5. **Prop. 22(ii)** ("el operador transversal es autoadjunto") is the special case where P is
   scalar at the symmetric point, Z_P = Z_E.

**Prescription.**
- **Paper.** Rewrite the K.13 paragraph "Retardo en la observación" (the ρ + κ sentences) and the
  "Una definición, tres normas" table. Add a fourth row: "métrica P⁻¹ (energía libre conjunta) —
  convergencia global + espectro real; unicidad falla". Restate the η₀ sentence exactly.
- **Supplementary.** Update the §6.4 rows for the delay/EMA blocks from "idealization" to
  "instance, via the rescaling of Prop. 25(iii)".
- **Coq.** Correct the honest-scope line inside `EmaSymmetricBlocksSafe.v` (§XIX: a retraction
  reaches every surface, including a file's own header). The rescaling lemma itself is small
  linear algebra (a block-diagonal similarity of a symmetric matrix product), native block.

### C29 — Three failure modes, one axis per scale (P1, framing for paper A and the Nature version)

After C27–C28, every way fast stability can fail on the coupled map has a named cause, and the
causes are disjoint:

| Failure | Cause | Where |
|---|---|---|
| absence | origin outside a bank's hull: Φ not coercive | `FastEquilibriumNeedsOriginInHull.v` |
| repeller | a loop with sym K ⊀ 0 | Prop. 24(ii)–(iii) |
| multistability | bilinear encounter: Φ not jointly convex | C27(2), K.13 7/24 |
| rotation | non-reciprocal encounter: no joint Φ | C27(4), K.8's A |

and nothing else on the reciprocal, linear-value family. The fourth row is the same
reciprocal/non-reciprocal (S/A) axis that K.8 and Prop. 7 draw for the **slow** game, so the
sign axis is one axis at both timescales.

**Prescription.** One table in K.12 next to "Una función, dos escalas", and the trichotomy of C1
recast as this four-row list. §1.1 gains the Nature sentence from C27. No new mathematics.

**Resolution of C27–C29 (2026-10-10, after "fix them all").**
- **Mechanized.** `coq/theories/CoupledFreeEnergyIsLyapunov.v`: 13 Qed, stdlib only, reusing
  `EquilibriumIsIProjection.v` and `FreeEnergyIsFastLyapunov.v`; `check.sh` and native `coqc`
  exit 0. It covers any number of regions and encounters, with the union described by
  membership indicators s_P + s_E − s_P s_E = 1:
  - `cfe_Z_split`: Z = Z_P + Z_E − X;
  - `cfe_first_order_split` and `cfe_share_form`: the cross terms cancel;
  - `cfe_ascent` and `cfe_descent`;
  - `cfe_coupled_step`: with both loops dissipative, the coupled step lowers Φ;
  - `cfe_coercive`;
  - `cfe_asymmetry_is_the_preconditioner`, `cfe_rescaled_symmetric` and
    `cfe_rescaled_block_entry`: C28's κ = 0 in the rescaled units, with the block structure
    kept;
  - `cfe_nonreciprocal_no_real_eigenvalue`;
  - `cfe_witness`.

  Marked ◐. Not mechanized:
  - the existence of Φ's minimum (compactness) and the limit step (LaSalle, or Łojasiewicz for
    convergence to one point);
  - the reality of a real symmetric matrix's spectrum (standard);
  - the explicit step bound on a sublevel set;
  - live EMA copies on the pair.
- **Regenerable numbers.** `analysis/coupled_free_energy_check.py` (artifact
  `artifacts/coupled_free_energy_check.json`, test `tests/test_coupled_free_energy.py`). It
  covers the K.13 satiated instance (identity, Φ along the ODE and the paper's map, real spectra,
  stable ⟺ H ≻ 0, the rescaled asymmetry, exact η₀), general reciprocal coupling, and
  non-reciprocal spectra.
- **Paper.**
  - **Proposition 25** in K.13, after Prop. 24's discussion, with its proof, "Lo que
    reorganiza", the prior art and scope. The anchor was generated, and the registry is at
    66 results. Found while writing: (ii) also gives **coupled existence** for any invertible
    value channels, since the minimum of a coercive Φ is an equilibrium of the pair. That closes
    the "existencia conjunta" clause of Appendix N 1 for reciprocal coupling.
  - Prop. 24's "Lo que reorganiza" now points to Prop. 25, and the open question is narrowed to
    non-linear families and non-reciprocal coupling.
  - §1.1: the reciprocal case plus the Nature sentence. §4.5 and §5 (problem paragraph and the
    multistability row: "unicidad", not "estabilidad global"). The §5 delay row: the satiated
    game needs no margin.
  - §6.1 item 3(a): one sentence.
  - §6.4: the existence row, the Prop. 24 row, a **new Prop. 25 row (◐)**, and the Definición 7
    row.
  - K.4: the fourth-warning exception; the κ sentence (units, exact η₀); EMA blocks apply to the
    instance; **a fourth row in "Una definición, tres normas"**; the uniqueness/convergence
    split.
  - K.10: one sentence.
  - K.12: a two-player row in "Una función, dos escalas" and **the four-failure-modes table**
    (C29).
  - K.13: the hypothesis-table row; the instances table, now "siete instancias", with a
    Prop. 25 row; the delay paragraph ("medida, no probada" → follows from Prop. 25(iv); ρ + κ
    measured hypothesis → not needed; η₀ exact).
  - Appendix N 1(b) and the existence clause.
  - References: Absil–Mahony–Andrews 2005, Cohen–Grossberg 1983, Fruchart–Hanai–Littlewood–
    Vitelli 2021, Hopfield 1984, all verified on Crossref; now 176 entries.
  - Counts: 209 WASM theories at 45,485 lines; native block 7,661 lines (two headers edited).
- **§XIX reach.**
  - `EmaSymmetricBlocksSafe.v`: its own "covers the symmetric idealization, not the instance"
    scope line is corrected.
  - `DelaySymmetricBlocksSafe.v`: an instance note.
  - `analysis/delay_general_softmax.py`: the "measured, not proved" docstring.
  - The verification-table rows for both native files and for the existence row.
  - NUCLEO: the old "GLOBAL es falsa" entry is qualified (falsa como unicidad), and a new entry
    added.
- **Supplementary.** TEST_SUMMARY row; TODOS (four pending items); README and CLAUDE.md =
  AGENTS.md counts.
- **Artifact numbers.** The committed artifact differs slightly from the scratchpad runs quoted in
  C27, and the artifact numbers are the ones that stand:
  - identity error 1.8·10⁻¹⁵;
  - reciprocal coupling: all 80 runs reach residual < 10⁻⁶;
  - non-reciprocal coupling: complex spectrum in **38/40** with the script's seed, not 40/40.
    Non-reciprocity permits rotation; it does not force it.

## Ninth pass (2026-10-11): what reciprocity is, and what it is not

Pass eight closed the reciprocal coupled map (Prop. 25) and drew one conclusion on every surface:
"el eje de signo es uno a las dos escalas" (K.12 after the four-modes table, K.13's "Lo que
reorganiza"), plus the Nature sentence "para ciclar hace falta atención no recíproca", tied to
Fruchart et al.'s time-dependent phases as "que es (v)". This pass probes those three claims
directly, sweeping the reciprocity parameter c in the model where E scores the encounter as c
times P's score (c = 1 reciprocal, c = −1 pursuit–evasion). Two claims are overstated; the third
is exactly right and has a stronger, classical name. Scratch probes are in the session
scratchpad; nothing in the repo has changed.

### C30 — Same sign is not reciprocity: the fast axis is equality, not sign (P0, correctness)

**Claim on the page.** K.13 "Lo que reorganiza": "El cambio de unidades simetriza syss los
acoplamientos tienen el mismo signo, y acá los «signos» son partes de una partición, positivas
por construcción. Por lo tanto el juego saciado está siempre del lado simetrizable del eje de
signo." K.12: "el eje de signo es uno a las dos escalas."

**What is true.** The encounter enters each player's centroid **twice**: as a place (the
region is the other's state) and as a score (its logit). In the scalar channel, at an
equilibrium (ḡ = 0), the cross entries of the Jacobian are

  J_pe = −π^P_X g (1 + g·pe),   J_ep = −π^E_X c g (1 + c g·pe),

so sign(J_pe J_ep) = sign( c (1 + g·pe)(1 + c g·pe) ). Measured on Newton-found equilibria,
d = 1, 200 random instances per c: the formula's sign matches the Jacobian's in **2225/2225**
equilibria. Consequences:
- c = 1 (reciprocal): the product is (1 + g·pe)² ≥ 0, a **square**. Never complex (0/568).
- c < 0: the product is ≤ 0 always; complex in 486/526.
- 0 < c ≠ 1: the product is negative in the window pe ∈ (−1/g, −1/(cg)), and the spectrum is
  complex there: 22/559 at c = 0.2, 36/572 at c = 5. Same nominal sign, still rotating. The same
  happens with d = 3 (6/139 at c = 0.2, 26/187 at c = 5, 36/187 at c = 10).

So the reason the satiated game is symmetrizable is **not** that shares are positive "signs". It
is that the two cross blocks are the same off-diagonal block H_pe of one symmetric Hessian, left-
multiplied by positive shares: the product is 𝒫_P 𝒫_E H_pe², a square times positives. The
scalar sign criterion of Prop. 7(iii-bis) is the 2×2 shadow of a **reciprocity** criterion;
on the fast map the nominal sign of the coupling decides nothing.

**Prescription.**
- K.13 bullet: replace the "signos positivos por construcción" justification with "el producto
  de los acoplamientos cruzados es 𝒫_P𝒫_E H_pe², un cuadrado por partes positivas"; add one
  sentence that the same nominal sign with c ≠ 1 can rotate, because the encounter enters as
  place and as score.
- K.12 and K.13: "el eje de signo es uno a las dos escalas" → "el eje es la reciprocidad, a las
  dos escalas; el signo de bc es su lectura en el canal escalar del juego lento".
- Coq (cheap, stdlib): `scalar_cross_product_reciprocal_is_square` and a witness with c > 0,
  c ≠ 1 and a complex pair, in `CoupledFreeEnergyIsLyapunov.v`, so the caveat lives in the file.
- Artifact: add the c-sweep to `coupled_free_energy_check.py` with the sign-formula agreement.

### C31 — Non-reciprocity is necessary for cycling, not sufficient; (v) is a damped spiral (P0 for the Nature version)

**Claim on the page.** Prop. 25(v) proves a complex pair at the symmetric point, −h ± ig with
h > 0: a **damped** spiral. The paragraph after it says Fruchart et al.'s time-dependent phases
"es (v)", and K.12's fourth row reads "rotación".

**What is true.**
1. **In one dimension no coupling cycles, reciprocal or not.** Each player's own block is
   ∂ḡ_P/∂p = Var_π(region) ≥ 0 (the logit is p·r), so div f = −Var_P − Var_E < 0 off the
   degenerate set: Bendixson–Dulac forbids periodic orbits in the plane for **every** c.
   Measured: every d = 1 run flagged as "sustained oscillation" (c = −1, −0.3, 0.2, 5) decays
   on continuation (amplitudes 0.13 → 0.0015 → 0; 3.87 → 1.53 → 0.90 → 0.59 with no period).
2. **In d ≥ 2 the flow is volume-contracting everywhere** (tr J = −tr Cov_P − tr Cov_E < 0) but
   that does not forbid cycles. Targeted search (small own banks, strong encounter, c ∈ {−1,
   −0.5}): **no sustained oscillation in 108 instances** (d ∈ {2, 3}, own banks scaled 0.05,
   0.2 and 0.6, g ∈ {1, 2.5, 5}). The one run flagged is a weakly damped spiral: amplitude
   0.76 → 0.56 → 0.17 → 0.06, contracting to the origin. Together with the 22 runs flagged in the
   first sweep, all of which decay, **no limit cycle has been exhibited in this family for any
   coupling**.
3. **Pure pursuit–evasion is close to a monotone game.** With c = −1 the cross blocks are
   antisymmetric up to the score terms g²(π_X + π'_X) e pᵀ and the share difference; where the
   own covariances dominate them, the game is diagonally strictly convex in Rosen's sense
   (Rosen 1965, Econometrica 33:520–534, doi:10.2307/1911749, verified on Crossref) and has a
   **unique, globally stable** equilibrium. Zero-sum attention converges by a different
   mechanism, monotonicity instead of a potential.
4. The artifact's `equilibria_with_complex_spectrum` evaluates the Jacobian at the end of an
   RK4 run without checking that the end point is an equilibrium (the d = 2 runs mostly are; the
   counter cannot tell). A detector defect, not a wrong number yet.

**What this does to the Nature sentence.** "Para ciclar hace falta atención no recíproca" is
true but, on the evidence, close to vacuous: nothing cycles here. The sharp, proved contrast is
one level down: **reciprocal attention cannot even spiral** (real spectrum, Prop. 25(iv)), and
non-reciprocal attention spirals but, as far as anything shows, still converges, and provably
cannot cycle in one dimension. The analogy with Fruchart et al. is to their exceptional-point
germ, not to their time-dependent phases.

**Prescription.**
- §1.1 and K.13: "pero no pueden ciclar; para ciclar hace falta atención no recíproca" →
  "ni siquiera pueden girar: su espectro es real. Girar requiere atención no recíproca, y aun
  así, en lo medido, el giro se amortigua." Keep the cycle question as the open one.
- "que es (v)" → "(v) es su germen: el espectro complejo, amortiguado". The K.12 row
  "rotación" → "rotación (amortiguada)".
- Add the d = 1 Bendixson–Dulac statement as Prop. 25(vi) or a remark. The divergence
  identity is stdlib algebra; Bendixson itself shares Prop. 13's ∅ reason (planar topology).
- TODOS (d) "an explicit limit cycle under non-reciprocity" becomes "in d ≥ 2, and only there".
- Fix the artifact counter: gate on the residual.

### C32 — Prop. 25 is an exact ordinal potential game, and that closes a listed identification (P1, framing + one TODO)

Φ = ln(Z_P(p, e) + Z_E^own(e)) = ln(e^{φ_P(p; e)} + Z_E^own(e)), where Z_E^own = Σ_j e^{eᵀMᵀd_j}
does not depend on p. So at fixed e, Φ is a **strictly increasing function of P's own cost**
φ_P, and symmetrically for E. That is the definition of an **ordinal potential** (Monderer and
Shapley 1996, already reference 111). Consequences:
- Prop. 25(i) is one line: ∂_pΦ = (e^{φ_P}/Z) ∂_pφ_P = (Z_P/Z) ∂_pφ_P.
- **Alternating updates need no joint step bound.** If P moves with e frozen and its own step
  lowers φ_P (the one-player descent lemma of Prop. 24, any η below its own smoothness bound),
  then Φ drops; then E moves. The bilinear increment Δpᵀ M Δe that forces the level-set step
  bound appears only in **simultaneous** updates. That closes TODOS (b) for the Gauss–Seidel
  schedule and isolates what remains to the Jacobi schedule.
- §XIX: the "Identificaciones señaladas, no desarrolladas" bullet still says "S_J puro es un
  juego potencial en el sentido de Monderer y Shapley (1996). Falta para ser resultado". On the
  fast map, Prop. 25 **is** that result. Update the bullet to point to it and keep the slow-game
  half open.
- Coq: `cfe_ordinal_potential` (Z_P(p') ≤ Z_P(p) at fixed e ⇒ Φ(p') ≤ Φ(p)) is immediate from
  `cfe_Z_split`; `cfe_alternating_step` composes it with the one-player descent.

### C33 — Multistability forces a saddle: the separatrix is a theorem (P1, sharpens Prop. 25(iii))

Prop. 25(iii) says Φ "puede tener varios mínimos locales". There is more. Φ is coercive and
smooth, so it satisfies Palais–Smale, and the **mountain pass theorem** (Ambrosetti and
Rabinowitz 1973, J. Funct. Anal. 14:349–381, doi:10.1016/0022-1236(73)90051-7, verified on
Crossref) gives: two strict local minima force a third critical point that is not a local
minimum. On the satiated branch, (iv) makes it an **unstable equilibrium**, and by Sylvester's
inertia law its number of unstable directions equals the number of negative eigenvalues of H.
Globally, Poincaré–Hopf for a coercive Morse Φ gives Σ(−1)^{index} = 1 over all equilibria.

Measured on the 24 K.13 instances (Newton from 300 starts each, Morse index from H):
- Σ(−1)^{index} = 1 in **24/24**;
- the 7 multistable instances are **exactly** two minima plus one index-1 saddle each; the 17
  others have a single equilibrium. This reproduces the 7/24 count from a different
  computation (Newton on the field, not descent from random starts).

So "multistability" becomes a structural statement with a predicted object: one saddle per extra
minimum at least, whose stable manifold is the basin boundary. A referee can check it, and it
says where a perturbation switches the pair's outcome.

**Prescription.** One sentence plus the citation in Prop. 25(iii) (or its "Lo que reorganiza");
the Morse count in the artifact and the test.

### Recommended order

C30 first (a false justification and a false unification on two surfaces). Then C31 (the Nature
sentence's evidence, and the K.12 row). C32 and C33 are additions that make Prop. 25 shorter to
prove and harder to dismiss.

**Resolution of C30–C33 (2026-10-11, after "fix them all").**
- **Coq.** Nine new results in `CoupledFreeEnergyIsLyapunov.v`, stdlib only; `check.sh` and native
  `coqc` exit 0:
  - `cfe_Phi_ordinal_split`, `cfe_ordinal_potential(_strict)`, `cfe_alternating_step` (C32);
  - `cfe_own_block_is_variance`, `cfe_own_block_nonneg` (C31);
  - `cfe_reciprocal_cross_is_square`, `cfe_same_sign_is_not_reciprocal`,
    `cfe_negative_cross_product_rotates` (C30, with the counterexample in the file).

  The file now has **25 Qed**. Its header had said 13 since pass eight while the file had 16.
  Checking that turned up four more stale headers: `DiscreteDerivativeFromCovariance.v` 6→7,
  `EquilibriumIsIProjection.v` 16→20, `FourierWalshGeneralN.v` 21→25,
  `RotationGaugeGeneralDim.v` 12→15. All are corrected in their headers, TEST_SUMMARY, the
  verification table, NUCLEO, TODOS and one test docstring. CHANGELOG and earlier review entries
  are left as historical record.
- **New guard.** `tests/test_coq_header_qed_counts.py` checks that every canonical
  "(* N Qed, 0 Admitted" header matches its file. It is validated against a hand-read sample
  (one candidate cited another file's count and is excluded by the pattern) and is shown to fail
  on a synthetic mismatch.
- **Artifact.** `analysis/coupled_free_energy_check.py` gains four sections, regenerated with
  every number as quoted in the pass:
  - the c-sweep;
  - the planar divergence identity (error 3·10⁻⁹);
  - the Morse count;
  - the cycle search (108 instances, 1 flagged by the short test, 0 sustained after a
    continuation ten times longer).

  The non-reciprocal counter now reads the Jacobian only at runs that reached an equilibrium:
  all 40 do, and 38 have a complex spectrum, so the earlier number stands. The test checks the
  new sections.
- **Paper.**
  - **Prop. 25:**
    - (i) gains the ordinal-potential form;
    - (ii) gains the alternating schedule;
    - (iii) gains the mountain-pass / Poincaré–Hopf trace;
    - (v) becomes "Reciprocidad, no signo", with the place-and-score formula;
    - a new (vi) "Girar no es ciclar", stated for the satiated branch.

    The proof covers each part.
  - **"Lo que reorganiza":**
    - the multistability bullet carries the Morse measurement;
    - the κ bullet's reason is now the square 𝒫_P𝒫_E H_pe² instead of positive "signs";
    - "El eje de signo es uno a las dos escalas" becomes "El eje es la reciprocidad, no el
      signo", with the sweep numbers;
    - a new bullet says that Prop. 25 closes the Monderer–Shapley identification.
  - **Precedents paragraph:** "que es (v)" becomes the germ reading. It adds the cycle-search
    result and Rosen's monotone mechanism, and the Nature sentence is rewritten. The scope
    paragraph and the open problem now name the simultaneous step bound and cycles in d ≥ 2.
  - **Other surfaces:**
    - §1.1 sentence;
    - §6.1 item 3(a);
    - K.12 rotation row and the sentence after the table;
    - K.13 instances row;
    - §6.4 row;
    - the "Identificaciones señaladas" bullet, whose fast half is now a result.
  - **References:** Ambrosetti–Rabinowitz 1973 and Rosen 1965, both checked on Crossref; 178
    entries.
  - **Counts:** WASM 209 theories, 45,581 lines. The registry is rebuilt (66 results).
- **Loss audit** against the pre-pass backup: only the four deliberate rewrites,
  reference-renumbering fragments and the corrected count.

## Tenth pass (2026-10-12): contradictions and nonsense, whole paper read front to back

Scope: `manuscript/paper.md` read in full (7224 lines), then the claims that recur on other
surfaces grepped across the repo. Numbers re-derived where possible (Prop. 9 algebra, Corolario
2bis, Appendix J tables against §4.6, T* values in F.6, Prop. 23(i)/(v) curvature, Coq counts:
209 theories / 45581 lines / 92 files with `Hypothesis` / two declared `Axiom`s — all hold).
Line numbers are paper.md at the time of the pass. Nothing has been edited.

### P0 — contradictions a referee reaches on a first read

- **D1. Prop. 4 inverts Definition 5, and then contradicts K.4.** Def. 5 scales the *person*
  (Ep=λp; |λ|<1 ⇒ p→0, dissolution). Prop. 4 reuses the reading for the *perturbation* δ about
  x*: "(i) ρ(J)<1 ⇒ ‖δ_t‖→0 (disolución hacia p*)" and "(iii) la continuación lineal exige
  ρ(J)=1" (l.668–681). But δ→0 is returning to one's own fixed point — persistence, not
  dissolution. And K.4's fast-stability hypothesis demands ρ(D_xF)<1 on the **same** Jacobian
  of the **same** map (Prop. 4 says "el Jacobiano del mapa completo"); the K.13 table even says
  "La Proposición 4 da el criterio local (ρ(D_xF)<1)" (l.4717). Read literally, every result
  conditional on fast stability is conditional on both players dissolving. Fix the object, not
  the wording: continuation is a property of the state (or of a neutral/identity mode such as
  Obs. 5ter's consensus direction), stability of the perturbation is a different statement.
- **D2. Appendix B's "weight decay buys margin one-to-one" vs Prop. 23.** B (l.1575–1585) and
  the §5 row (l.920): J↦J+μI, κ₀↦κ₀+μ, "pasado un umbral **cualquier** Jacobiano se vuelve
  positivo-estable". Prop. 23(iii): at d≥2 the rotation-gauge zero survives weight decay
  ("con o sin weight decay", l.3967–3969; also §6.2 l.1211); the Teorema 1 row (l.1420): the
  nontrivial equilibrium becomes a saddle. Cause: the shift holds at a fixed θ, but weight decay
  moves the stationary points. State it as a statement about a fixed point that stays
  stationary (the origin), or drop "cualquier".
- **D3. Appendix D's entropy reading vs Definition 1.** D (l.1889–1896): ⟨s⟩ has H(w) at its
  ceiling, ⟨/s⟩ has H(w)→0, "la vida es la banda donde H(w) ni es 0 ni su techo". But by Def. 1,
  dissolution p→0 gives N=W_q p→0, all valences 0, uniform attention, H=ln R — the ceiling,
  same as birth. And in the flagship worked case (T→0, Prop. 1) H(w)=0 for every pattern,
  living ones included; Obs. 13 itself introduces "vivo-pero-enfocado". Rewrite D on the
  (H, d)/𝔈 diagnostic of Obs. 13 or cut the life-as-entropy-band claim.
- **D4. "γ=1 es el punto fijo del reescalado" is false and is not what the Coq file proves.**
  §3.1 l.429–431 and the §6.4 row l.1400 (also `sources/coq-verification-table.md`). The map
  γ↦(β/α)γ fixes only γ=0 when α≠β, and when α=β it fixes every γ. `BothFreedomsAreGaugeInvariant.v`
  proves invariance of the threshold under commensurable units — which holds for any threshold.
  What singles out 1 is the subtraction ṡ=u−v: r′=1−γ, so 1 is the slope of the diagonal.
- **D5. How many regimes close one-player fast stability: four or three.** Four: §1.1 l.116,
  K.10 heading and table, K.13 table (Prop. 24). Three or fewer: §4.5 l.784–785, §5 l.936–937,
  K intro l.3050–3054 and l.3122, K.4 l.3596–3597 ("de los tres que K.10 enumera"), K.8
  l.4337–4348 ("dos… más un tercero"). The Prop. 24 retraction did not reach these surfaces.
- **D6. K.4: "W_v is the only parameter that decides, so stability is fixed at
  initialization"** (l.3544–3553) vs Prop. 24 (the loop K=W_qW_v, and W_q is learned), §6.4
  ("el criterio del paper es el signo de Cov_w(V,C)W_q") and Prop. 25 (reciprocity, set by the
  QK circuits). True only for the small-gain sufficient criterion; scope it there.
- **D7. K.4: "without a unique, globally stable x*(θ), Lemma 2's J is not even well defined"**
  (l.3590–3593) vs Lemma 2 and Theorem 1, which explicitly consume only the local branch
  (l.3237, 3605, 4172). The next sentence ("para la atención softmax real, la estabilidad rápida
  es falsa ahí, Observación 7") over-generalises one R=2 instance.
- **D8. K.8: "a rotational regime at the fast scale without needing A≠0"** (l.4320–4322). In
  Prop. 3 with a=1, M=[[0,1],[γ,0]] has antisymmetric part ≠0 whenever γ≠1, and Prop. 7(iii),
  one page earlier, says every complex eigenvalue requires A≠0. Same passage (l.4308–4313):
  "todo régimen rotacional tiene las entradas fuera de la diagonal de signo opuesto" is
  2×2-only; the 3-cycle permutation matrix (nonnegative off-diagonal) has complex eigenvalues.
- **D9. Definition 6, Lemma 1 and block A of E.3 do not fit together.** On a bounded board,
  Lemma 1 makes every orbit eventually periodic — which empties c-marginal (defined as "no
  eventualmente periódica") and bounded chaos, yet F1 marks c-marginal ⊢ (rule 110, whose
  universality needs an unbounded board) and rule 30 caos-acotado; F.2/F.3 repeat "por el Lema 1
  … caos acotado, nunca escape". On the infinite board escape is excluded by compactness of
  A^ℤ, not by Lemma 1. Separately, Def. 6's "caos-acotado = acotada con Λ>0" admits a planar
  orbit on a saddle's stable manifold or on a repelling cycle, so Prop. 13 ("ningún flujo C¹
  en el plano sostiene sensibilidad exponencial en un acotado") is false against Def. 6 as
  written. Needs a proper chaos definition (Λ>0 on an attractor, or positive entropy).
- **D10. Conclusion vs F.5.** §7: "por indecidibilidad en el universal —, saberlo exige
  perturbarse". F.5: undecidability has "sin remedio general, ni perturbando ni simulando" —
  and F.5 calls it an "ancla del principio de medición por perturbación", which it cannot be
  if perturbing does not help.

### P1 — local falsehoods and inconsistencies

- **D11. Figure 2 caption contradicts itself, and the script:** "el signo de Λ … es lectura
  empírica de esta simulación (≈)" and, in the same caption, "no medido en esta figura".
  `analysis/fig_ca_regimes.py` hard-codes the Λ labels and labels rule 30 "caótica → fuga"
  (escape), against "nunca escape".
- **D12. Zenón row (l.401):** "la brecha de la EDO continua nunca llega exactamente a cero".
  Under Def. 3 at constant effort ṡ=u−v<0 is constant, so the gap closes in finite time s₀/r.
- **D13. Corolario 6 lacks "g no constante".** g≡1 gives φ=s_i, a single character, which
  survives every T by Prop. 21(ii); the proof invokes 21(iii), which excludes constants.
- **D14. Obs. 13 vitality table:** "H(w)>0, d=1: imposible bajo Def. 1 (w indeterminado)" is
  false — w depends on valences, not virtues, so identical virtues with spread attention is
  ordinary. And d=1 makes b≡V constant, so p drifts linearly (escape), not an absorbing state;
  "#{V_i}=1 por definición" in the proof is not what Def. 6 defines.
- **D15. Prop. 14(v)** "refutes" "rotation never destabilizes alone" with S=diag(1,1,−1), which
  is already a saddle at ω=0: rotation deepens an instability, it doesn't create one. The
  paragraph after it (l.6056–6058) says ‖B_A‖² adds to det — Prop. 14(i) adds it to e₂; at m=3
  det = det S + ωᵀSω can fall.
- **D16. Appendix J defines "|λ| := R₀"** (l.2894): a ratio named as a multiplier, while the
  measured |λ₀|=1+η(gλ′−μ′); the same appendix closes with "cada lectura declara su unidad".
- **D17. K.1 Hopf procedure sign.** Written for θ̇=Jθ+F with B,C from ḡ; the slow ODE is
  θ̇=−ḡ with J=Dḡ, so the linear part is −J. As written it computes l₁ of the time-reversed
  flow and swaps super/subcritical.
- **D18. Obs. 6** says it is the instance (p,q,f,x₀)=(m,m,…) of Appendix B's principle; B's own
  table says that row is p=m, q=n, "no p=q=m".
- **D19. Corolario 3 sets B_A=+A₁₂e₁e₂; Prop. 12 sets B_A=−A₁₂e₁e₂.**
- **D20. T_c amplitude counts.** The artifact (`delay_general_softmax.json`: 24 amplitude
  configurations, 2 measurements each; 12 threshold) and §5 ("24 instancias, 48 mediciones")
  agree; K.13 l.5269 ("24 mediciones … sobre 27 configuraciones") and the §6.4 Prop. 22 row
  ("24 mediciones no circulares") are stale from the "36 sobre 27" era.
- **D21. Prop. 25 ∅ list:** "realidad del espectro de una matriz simétrica — no mecanizada",
  while the native block has `real_spectral_theorem` (the Prop. 14 row).
- **D22. Corolario 1 is ◐ with no named open link** — its row argues the content is covered by
  ⊢ Prop. 3(ii) — against §6.4's own ◐ convention.
- **D23. §6.1 item 12:** "el grado 2 se anula exactamente cuando comparten regla (Cor. 5) …
  activándose sólo con reglas heterogéneas". Cor. 5 is one direction, and M.4 itself says the
  scalar CA encoding kills grade 2 for heterogeneous rules too.
- **D24. §5 l.939 and N.1(b) l.6721:** "fuera de la rama saciada es falsa en un entorno
  abierto" reads as universal; Prop. 24 proves global stability on an open cone off that
  branch.
- **D25. K.4 l.3472:** "la brecha es exactamente global-contra-local … Todo esto está
  mecanizado" vs l.3481: "es la lectura que la evidencia sostiene, no un teorema".
- **D26. K.4 l.3331–3333:** "es teorema para el par, con μ y β … estimados por muestreo" — with
  sampled constants it is a numerical certificate, and the same paragraph says the DG constant
  is still by hand.
- **D27. Obs. 5ter:** the consensus eigenvalue 1 is read through "1−γ" as "margen cero, el filo
  del Corolario 1". Under its own mapping (eigenvalue = 1−γ) that is γ=0 — maximal goal-freedom
  — so the passage mixes the two axes the paper says must not be mixed.
- **D28. Appendix B, reactivity:** λ_max(½(E+Eᵀ)) and the logarithmic norm are continuous-time;
  for the discrete map with |λ|<1, transient growth is σ_max(E)>1.
- **D29. "Sólo la rotación neutra da Λ=0"** (B l.1537, E.1 l.1989) vs B's own x−x³ (stable, Λ=0).
- **D30. Appendix B table, row C:** p=q=d and route (d) S+A, but b∈ℝ^{d_v} with d_v≠d in
  general (Def. 1 insists they are independent).
- **D31. §4.1 l.586:** "el caso general se trata en la Proposición 6" — it is Prop. 4.
- **D32. §4.5 l.773:** "A crea la Reina Roja rotacional (ciclos sin convergencia)" vs Prop. 7(ii)
  and the Prop. 12 LQ check ("la parte adversarial nunca es la causa"; failure is tr S_J≤0).
- **D33. K.8 l.4329:** RR2 "alta-continuación" — Def. 9 includes growing oscillation (escape);
  the cited "§6.1 ítem 1" is the wrong item.
- **D34. H.6 corollary:** "Para T≥T* (Clase 3/4) … F_CA no es Lipschitz" conflates the
  temperature threshold with Wolfram classes; F_CA does not depend on T.
- **D35. H.7 corollary:** "la dimensión certifica la no-bisimulación" vs Prop. 1, a bisimulation
  between spaces of different dimension.
- **D36. §6.2 DPO bullet:** deterministic collapse as τ→0 is called "exactamente el régimen de
  escape" — it is the T→0 corner (the CA limit), not divergence.
- **D37. §6.2 RSI bullet:** the "two failure modes that Def. 9 and Prop. 9 characterize" include
  "persecución (γ>1, Def. 4)", which neither characterizes.
- **D38. E.4:** "γ exige dos jugadores acoplados para estar siquiera definido" vs γ=0 = "entorno
  inerte" (abstract, §4.4).
- **D39. E.3 F6 ciclo "~":** Prop. 3 with ac=−1 gives exact period-4 cycles of two fixed linear
  maps (⊢ in prose), the analogue of F8's neutral cycle, which is marked ⊢.
- **D40. Corolario 4(iv):** "Reina Roja si ω>√(−det S_J), inconcluso si no" — with tr S_J=0 and
  det J>0 the "si no" branch is empty.
- **D41. Obs. 16:** "el criterio dice exactamente que la conducta decrece en toda dirección de
  bit" — stability needs only the W_q-weighted sum.
- **D42. Material suplementario** omits `coupled_free_energy_check`, `fast_lyapunov_check` and
  `delay_general_softmax` (Props. 24–25, 7/24, 144/144, 24/24, 2225, 108), while §4.6/J promise
  every number is regenerable from it.
- **D43. Status of Appendix L:** §1.1 "tercer hilo, propuesto y no derivado" and §6.3 "L y M,
  las dos construcciones más especulativas" vs L hosting ⊢ results (Props. 12, 14, 15, 21) and
  the CA proof chain (Props. 16, 21, Cor. 6) that §1 calls the second thread.
- **D44. Other numbers and wording:**
  - G's intro says "cuatro excepciones", but there are five (G.12 proves Obs. 10, stated in
    K.13).
  - The K.2 table says "Local, teorema bajo la estabilidad rápida local" (circular).
  - K.14 says "γ y |λ| se computan sobre la EDO lenta"; they are fast-scale quantities.
  - K.12 says "está verificado que **no**" against K.4's own scope ("no alcanzable por la
    dinámica").
  - K.13 l.5326 says "desestabiliza desde ρ+κ≈1.24", but l.5272 says "entre 1 y 1.25 ninguno de
    119".
  - README l.146 says "208 + 39 teorías"; l.132 and l.158 say 209.

### P2 — references, notation, style

- **Wrong cross-references:**
  - Prop. 12 LQ check and H.1 cite 7(ii) for det J=2/Δ; it is 9(ii).
  - Glossary "Kaldor … Proposición 3 (§3.1)" should be §4.2.
  - K.17 "§4.3" for x∓x³ should be Appendix B.
  - K.4 "ciclos de Hopf (K.14)" should be K.1.
  - The K.2 table "(Lema 2, K.5)" should be K.4/K.15.
  - K.3 "C=(−1,0,1), V=C, la misma del párrafo de multiplicidad": that paragraph uses
    V=(−1,10,−1).
  - M.4 says "F4/F8" and then "F2/F4".
- **Pointers to nothing:**
  - Appendix A's Γ row says "más abajo en esta tabla", but there is no such row.
  - Appendix A's Λ row points to "Apéndices F–G"; it should be B.
- **Overloaded symbols:**
  - γ in consensus optimization (H.1).
  - ρ for J's budget fraction and for the delay parameter.
  - W_v changes type between Def. 1 (acting on e) and Prop. 24 (acting on C).
  - W_v*=y/ē is a vector division.
- **Mislabels:**
  - "Una definición, tres normas" has four rows, the last of which is not a norm.
  - "Proposición 1/F.6" for cube keys: Prop. 1 is one-hot, and F.6 says so.
- **Missing references:** Popoviciu and Krasnoselskii–Mann are invoked without a reference.
- **§VIII editing-history phrasing:**
  - "posterior a todo lo anterior", "una tercera pieza, que no estaba" and "el eslabón que
    faltaba" (K.4);
  - "se declararon aquí" (N.1).
- **Grammar:** the supplementary's opening sentence is ungrammatical.

### Recommended order

D1 first: it is the one that changes what the paper says the hypothesis of its main theorem
means. Then D2–D5 (cross-section contradictions a referee will cite against each other), D6–D10,
then the P1 list as a sweep with a loss audit, then P2.

### Resolution of the tenth pass (2026-10-12)

The user asked to fix everything ("fix them all"), then added "solve root causes, not
patches". The rule applied: where a claim was false, fix the claim, the definition, or the
proof; where a number had gone stale on a copy, make one place the source and add a guard.
Backups: scratchpad `paper.before10.md`, `cvt.before10.md`.

- **Definitions and objects (D1, D3, D9, D27).**
  - Prop. 4 now separates person from perturbation: dying perturbations are dissolution only
    around the degenerate state. Around an identity, ρ<1 is persistence, which is what fast
    stability requires.
  - Appendix D drops the entropy-band reading of life and death. H(w) is at its maximum for
    dissolution and is zero in the T→0 automaton; Obs. 13's (H, d) pair is what separates the
    cases.
  - Definition 6's bounded chaos is defined by the ω-limit set, which makes Prop. 13 true as
    stated.
  - Block A of E.3 is read on the infinite board, where escape is excluded by compactness.
  - Obs. 5ter reads the consensus eigenvalue on the continuation axis.
- **Scope corrected at the source (D2, D6, D7, D24–D26, D44).**
  - Weight decay: the shift holds only at a point that stays stationary.
  - The W_v-only claim is scoped to the small-gain route, against Prop. 24/25's loops.
  - Lemma 2 needs only the local branch.
  - "Falsa fuera de la rama saciada" becomes "del lado expansivo del lazo".
  - "Global-contra-local" is split into the weight-decay case (proved by boxes) and the band
    case (open).
  - The local fast-stability theorem is stated as conditional on certified constants.
  - K.12's refutation claim is scoped.
- **New proofs.**
  - `rotation_destabilizes_a_stable_game`: Prop. 14(v) gets a real destabilization witness,
    since its old example started at a saddle.
  - `cor1_converges_iff` and `cor1_gamma_zero_two_steps` move Corollary 1 to ⊢. The ◐ had no
    open link: the row treated Prop. 3(ii) as ∅ although it was closed on 2026-09-14.
  - Corollary 6 gains the missing "g no constante". With constant g the rule is a character
    and survives.
- **Claims that were wrong (D4, D8, D10–D16, D18–D19, D28–D41).**
  - γ=1 is chosen by the subtraction, not by a "fixed point of the rescaling". The paper, the
    table and the Coq file now say the same thing.
  - Fast rotation needs A≠0. The 2×2 sign rule is stated only in dimension 2, with the 3-cycle
    as the counterexample in dimension 3.
  - The conclusion no longer claims that perturbing remedies undecidability.
  - Figure 2 no longer claims to measure Λ, and the script no longer says rule 30 escapes. The
    figure was regenerated.
  - Fixed: the Zenón row, the Obs. 13 table, |λ| versus R₀ in Appendix J, the Hopf procedure
    on −J, Obs. 6's (m,n), and the sign of B_A.
  - Fixed: the T_c counts (48 measurements over 24 configurations), the real-spectrum ∅, the
    item-12 iff, and the reactivity's discrete versus continuous form.
  - Fixed: the Λ=0 cases, the Appendix B table dimensions, the Prop. 6 → Prop. 4 reference, and
    attributing non-convergence to A.
  - Fixed: the RR2 continuation reading, the H.6, H.7, DPO, RSI and E.4 statements, E.3 F6 (two
    cells to ⊢, census 22/9/4/13), Corollary 4(iv)'s empty branch, and Obs. 16's criterion.
- **Single source for counts (D5, D20, D42, D44).**
  - The regime count lives in K.10; other passages point to it without a numeral.
  - Material suplementario gains the three missing artifacts.
  - Appendix G's exception count is fixed.
  - README's theory count is fixed.
  - The Γ(i) glossary entry is removed: it was defined and used nowhere.
  - The misplaced delay-detector paragraph is moved next to the result it answers, with the
    difference between the two block families stated.
- **P2.**
  - Wrong cross-references and pointers to nothing.
  - Notation: ε for consensus optimization, ρ declared in the delay paragraph, W_v's type in
    Prop. 24, the scalar W_v*.
  - Section §VIII phrasing, the supplementary sentence, two bold spans crossing paragraphs, and
    "cuatro lecturas".
  - Three references added and checked: Krasnosel'skii 1955 (Math-Net.Ru rm7954), Mann 1953
    (doi:10.1090/S0002-9939-1953-0054846-3, Crossref) and Popoviciu 1935. The list now has 181
    entries, with the original order preserved.
- **Guards.** `tests/test_paper_restated_facts.py` has 9 tests. Run against the pre-pass copy,
  they catch these defects:
  - the regime count;
  - the bold spans;
  - four stale native Qed rows in the verification table, also fixed;
  - the T_c counts.

  They also check the E.3 census and the theory counts. `test_paper_numbers_match_artifacts.py`
  is updated to the new crossing-budget wording.
- **Logged, not fixed.** The Boolean-derivative Lyapunov exponent on Figure 2's simulation does
  not order the classes: rules 110 and 30 both come out ≈0.66, and rule 108 ≈0.77 (TODOS).
- **Loss audit:** only intended rewrites and renumbering fragments.

## Eleventh pass (2026-10-12): contradictions and nonsense, after the tenth-pass fixes

Scope: `manuscript/paper.md` read in full again (7309 lines), with the claims that recur on
other surfaces grepped across the repo. The authoritative run after the tenth pass was green
(972 passed). Line numbers refer to paper.md at the time of this pass. Nothing has been edited.

The main finding: the tenth pass fixed the person-versus-perturbation confusion in Proposition
4, but the same confusion survives one floor down, in Proposition 3, Corollary 1, §4.4,
Appendix B, Appendix N item 10 and K.8. The paper still gives |λ| two opposite valuations and
uses whichever one each sentence needs.

### P0 — contradictions a referee reaches on a first read

- **E1. |λ| has two valuations, and the paper switches between them sentence by sentence.**
  - **Definition 5.** It scales the person around the degenerate state: continuing is
    maximal at |λ|=1, and |λ|<1 is dissolution.
  - **Proposition 4 (repaired in the tenth pass).** Around an identity p*≠0, a dying
    perturbation means the identity *holds*. The continuation margin there is 1−ρ.
  - **Corollary 1 has no reading attached.** Its |λ| is a perturbation multiplier around the
    affine fixed point, so "contrae" is persistence. Without offsets (v₀=u₀=0) it is
    dissolution instead. E.3 F6 already says exactly this: vacío without offsets, an
    attractor fixed point with them.
  - **The proof that the paper uses both valuations.** §4.2 (l.646–653) and §6.1 item 2
    (l.996–997) say "más ayuda compra libertad-de-meta y cuesta libertad-de-continuación".
    That holds on γ∈(−1,0) only under the *margin* reading. N item 10 (l.6943) and the G.8
    concavity say "a medida que crece la libertad-de-meta, la libertad-de-continuación cae".
    That holds on γ∈[0,1) only under the *Definition 5* reading. Under either valuation, one
    of the two sentences is false.
  - **The same split elsewhere:**
    - §4.4 table and l.723: "Sólo |λ|=1 es vida", against E.1 (l.2013): "la vida es la banda
      central", which includes the attractor fixed point (ρ<1) and bounded chaos (Λ>0).
    - §4.4 l.750 says "esta aparente independencia se cierra exactamente". It ties the
      Definition 5 table to Corollary 1, which reads γ=0 as "aniquilación" in one place and
      as "converge en dos pasos" in the other.
    - Appendix B l.1574 says M=I−η_sJ is "el mismo tipo de mapa discreto E de la Definición
      5", with θ in the role of p. It is a perturbation map of Proposition 4's kind. B then
      calls κ₀ "el margen de continuación", a margin reading.
    - K.8 l.4383 says the neutral rotational Red Queen (κ₀=0) has "alta-continuación". By
      Appendix B's own reading, κ₀=0 is zero margin.
    - K.8 says the scalar Red Queen "se disuelve o escapa". Corollary 1 says γ>1 only
      escapes.
    - Appendix C (≈l.1877): "la libertad-de-continuación está en el filo, no en el caos". E.1
      puts bounded chaos inside the life band.
    - E.4 l.2137 and Appendix D l.1940 cite §4.4 for a "banda central" that §4.4 never
      defines.
    - §1 l.47–48 makes "ρ(J)=1" the general continuation edge.
  - **Root fix.** Define continuation once, by destiny: E.1's central band continues, and vacío
    or escape is ⟨/s⟩. Keep two linear instruments with stated scope:
    - Definition 5, around the degenerate state: continues iff |λ|=1.
    - Proposition 4, around x*: holds iff ρ<1, with margin 1−ρ.
    - Then attach a reading to Corollary 1 (with or without offsets) and rewrite each sentence
      above against that single definition.
- **E2. "Global fast stability is false in the analysed subsystems" contradicts Proposition 24.**
  - Where it is stated:
    - §1.1 (l.117), in bold;
    - the Theorem 1 row of §6.4 (l.1438);
    - the K.13 table cell (l.4774): "Falsa en los subsistemas analizados";
    - K.2 table (l.3813): "global, falsa";
    - N item 1(b) title.
  - The K.13 cell says the subsystems are false and, a clause later, that the one-player
    linear-channel case holds iff the loop is dissipative. K.10 lists four regimes in which it
    *holds*.
  - K.4 l.3640 already has the right sentence: "falsa en instancias concretas".
  - K.13 itself (l.4979) says the old phrase "describía la unicidad".
  - Single-source the status the way the regime count was.
- **E3. "Reciprocity excludes rotation / their spectrum is real" is proved only for symmetric
  loops.**
  - Where it is stated:
    - the title of Proposition 25 (l.4888 and the §6.4 row);
    - §1.1 (l.117): "ni siquiera pueden girar";
    - §6.1 item 3 (l.1027): "sólo un encuentro no recíproco puede rotar";
    - the K.13 one-sentence reading (l.5026): "su espectro es real";
    - K.12 (l.4711);
    - `sources/coq-verification-table.md` l.252.
  - Proposition 25(iv) gives a real spectrum only "si además K_P y K_E son simétricas". The
    Coq file proves non-real eigenvalues only for the non-reciprocal linearisation.
  - Proposition 24's own dissipative cone admits an antisymmetric part:
    K=−(BᵀB+εI)+(C−Cᵀ).
  - Checked numerically: a reciprocal pair (M=I, d=2) with K=[[−1,−1.5],[1.5,−1]] for both
    players converges (residual 4e−15). Its Jacobian has eigenvalues −0.44±0.60i and
    −0.17±0.20i, a damped rotation.
  - Fix: scope "real spectrum / cannot turn" to symmetric loops (the satiated branch).
    Non-reciprocity is what makes rotation possible *even with* symmetric loops.

### P1 — local falsehoods and inconsistencies

- **E4. K.4's weight-decay sentence contradicts its own §6.4 row.**
  - The "Alcance" box (l.3183–3184) says that in the scalar instance weight decay "la repara
    —mueve ese autovalor a −μ— y es parte del enunciado".
  - The Theorem 1 row says: at the origin J=μI (κ₀=μ); at the nontrivial u*, J has +2μ
    (transversal) and −2u*(1−μ²) (a saddle, the basin boundary).
  - So both the sign (κ₀'s convention is J) and the factor are wrong. Read as repairing κ₀>0,
    the sentence is also false at u*.
- **E5. K.4 says weight decay makes a.s. boundedness *hold*; K.14 says it is open.**
  - K.4 l.3503: "los conjuntos de subnivel son acotados y la acotación casi segura vale". K.4
    l.3515 says the same: "los iterados acotados son justo lo que el weight decay ya compra".
  - K.14 l.5598–5612: the local theorem holds "condicional a permanencia en cuenca … queda
    declarada abierta", and "la acotación casi segura sigue siendo hipótesis".
  - Cause: coercivity of each player's own objective bounds its sublevel sets. A pseudo-gradient
    game descends no single function, so the iterates need not stay in any sublevel set.
  - Fix: "weight decay restores the floor (coercivity); boundedness of the game's iterates does
    not follow and stays open (K.14)".
- **E6. K.4 says the slow halves are "falsas, no abiertas … lo que queda abierto no es una
  hipótesis del sistema sino la del schedule" (l.3462).**
  - Two paragraphs later (l.3517–3525), the refutation "no es alcanzable por la dinámica" and
    Lipschitz-on-the-band "es la lectura que la evidencia sostiene, no un teorema", which is open.
  - Say that the false hypotheses are the global ones, and that the restriction to the
    reachable set is open.
- **E7. The K.13 "Conclusión" (l.5457) predates Proposition 24.**
  - It says what remains outside is "sólo el campo genuinamente libre lejos de la línea
    atada-saciada".
  - Proposition 24 already closes the whole dissipative cone of linear channels, and §1.1, K.10
    and N item 1(b) say the open part is the *nonlinear* value channel.
  - It also ends with "Su aplicación exige trabajo futuro", which has no referent.
- **E8. K.12's "Cuatro modos de fallo" counts a converging behaviour as a failure.**
  - The fourth row (l.4711) is "rotación (amortiguada)" under "toda manera en que la
    estabilidad rápida global puede fallar".
  - A damped spiral converges.
  - Make it three failure modes plus the loss of the joint potential.
- **E9. Definition 6 is not a partition, and E.1 states a measurement as an "elementary fact".**
  - Complexity-marginal (bounded, not eventually periodic, persistent localised structures) and
    bounded chaos (bounded, ω-limit not only fixed/periodic/connections, Λ>0) overlap: rule 110
    satisfies both if Λ>0.
  - E.1 l.2019 lists "ciclo neutro y complejidad-marginal comparten Λ≈0" among "cuatro hechos
    elementales".
  - The tenth pass's own measurement (TODOS) gives the Boolean-derivative Λ of rule 110 ≈ 0.66,
    the same as rule 30.
  - Fix: state the precedence (or the overlap) in Definition 6. Drop the Λ≈0 claim, or state
    it as a literature heuristic tied to a named exponent.
- **E10. F.3's "Segunda" (l.2257) contradicts Appendix B.**
  - F.3 says "|λ|=1 es necesaria y no suficiente para la Clase 4".
  - Appendix B (l.1539): for rules 30 and 110, "ρ carece de referente", and F.3's own *first*
    precision says the CA object is Λ, not the spectral radius.
- **E11. E.1 says the two impossibilities each close "un bloque distinto de la tabla" (l.2010).**
  - The escape impossibility closes Block A's four "—" cells.
  - Proposition 13 closes no cell: F8's bounded-chaos cell is "~", and its note says the mark
    lives in m≥3.
- **E12. "Un still life es b→0, punto fijo" (§2.3 l.362, F.3).**
  - Under Proposition 1's *replacement* update p_{t+1}=b, a still life is b=p, not b→0.
  - b→0 is the residual reading, which F.1(i) says the CA does not use.
- **E13. G.7's verification of Observation 5 has a false step (l.2502).**
  - It says W_v "entra sólo por las virtudes V_i, que tras el softmax cancelan en el cociente
    S/Z".
  - The virtues do not cancel: b depends on W_v. The correct reason is that Z, and therefore
    F=−ln Z, does not contain W_v.
- **E14. Appendix C's Observation 4 has a sentence spliced by a parenthesis (l.1849).**
  - The text reads "…la Observación 5 sola.) y su tasa —…— es exactamente la covarianza…". The
    lowercase continuation is left orphaned after the closing parenthesis.
- **E15. Proposition 25(ii) attaches coercivity to the wrong clause.**
  - The statement reads: "Si además K_P+K_P^T≺0 …, Φ es coerciva".
  - The proof shows coercivity from the origin being interior alone, and existence (the first
    sentence) needs it.

### P2 — references, notation, style

- **§VIII self-reference** (the text narrating its own editing history):
  - K.13 l.4979: "ahora las dos cosas quedan separadas";
  - l.5272: "se midió primero y ahora se sigue";
  - l.5322: "(antes, «2β a 10 %»)";
  - K.14 l.5507: "El L_g² que esta constante llevaba antes";
  - l.5433: "el paso que Apéndice N, ítem 1(b), dejaba pendiente tras la Observación 11".
- **Wrong references:**
  - K.11 l.4684 cites "§4.5" for the multistable instances; it should be K.13.
  - Appendix D l.1940 and E.4 l.2137 cite "§4.4" for the central band; it should be E.1.
  - M.3 l.6701 says "concede más abajo"; the concession is above.
- **Notation:** K.4 l.3345 reuses μ for the strong-monotonicity constant, a few paragraphs from
  μ as weight decay. The disclaimer names μ′ and the EMA β, but not weight-decay μ.
- **Tautology:** §4.5 l.785: "positivo-estable (min Re λ>0) —suficiente con κ₀>0—" (κ₀ is
  min Re λ).
- **Wrong term:** K.10 l.4570: "cierran el Teorema 1" should be "cierran la estabilidad rápida".
- **Mixed axes:** K.9 l.4506 calls |αβ|<1 "Zenón de formas". That is the goal-axis label applied
  to the continuation axis.
- **Broken sentences:**
  - Proposition 14 row in §6.4 (l.1412): "Lo demás del inciso, incluido —…—" has no verb.
  - Observation 6 (l.4634): "Proposición 11(i) ahí da la parte antisimétrica … viene
    enteramente de Σ" has two verbs.
- **Glossary:** Appendix I calls γ>1 "un único autovalor real que no alcanza"; γ is a slope.

### Recommended order

1. E1, as one root-cause rewrite: a single definition of continuation by destiny, with
   Definition 5 and Proposition 4 as scoped instruments. Then Corollary 1, §4.2, §4.4, §6.1
   item 2, N item 10 / G.8, Appendix B, K.8, Appendix C, E.4, Appendix D and §1, each against
   it. Add a memory and a NUCLEO line, since it is the same mistake the tenth pass fixed one
   floor up.
2. E2 and E3, single-sourced the way the regime count was. Add a guard that fails if "global …
   falsa" appears unqualified, or if "espectro es real" appears without "simétric".
3. E4–E8 (K.4, K.12, K.13), together with the matching rows in the verification table.
4. E9–E15, then P2.

### Resolution of the eleventh pass (2026-10-12)

Every item was fixed at its cause. Changes to the claims themselves:

- **E1: continuation is now defined once, by destiny.**
  - A paragraph after Definition 5 ("Qué es continuar fuera del caso ideal") defines it as E.1's
    central band, with two scoped linear readings: Definition 5 around the degenerate state and
    Proposition 4 around an identity (margin 1−ρ).
  - Corollary 1's commentary now says which reading it uses: without offsets, Definition 5; with
    them, Proposition 4 (margin 1−√|γ|).
  - Rewritten against that one definition:
    - §1;
    - §4.2: "más ayuda" now reads "on γ<0, goal-freedom up and continuation margin down"; on
      0≤γ<1 the two rise together;
    - §4.4: the table header and "sólo |λ|=1 es vida" are scoped to the ideal case, and the
      bilateral link ties the crossing, not the valuation;
    - §6.1 item 2;
    - Appendix B: κ₀ is a Proposition 4 margin;
    - Appendix C: H(w) measures focus, not continuation;
    - Appendix D and E.4: references point to E.1 and §4.1;
    - G.8: the concavity now carries its margin reading;
    - K.8: the neutral rotational Red Queen continues with zero margin, and the scalar one
      escapes;
    - Appendix N item 10.
  - The §4.1 sentence calling λ′ "no un hecho espectral", which contradicted Observation 5ter, is
    also fixed.
- **E2: the status of global fast stability has one source, K.13.** §1.1, the Theorem 1 row of
  §6.4, the K.2 table and N item 1(b) now say "false in specific instances, decided with a linear
  channel". K.11 now speaks of uniqueness.
- **E3: rotation exclusion is scoped to symmetric loops.** The change reaches every statement of
  it:
  - the Proposition 25 title, (iv) and the §6.4 row;
  - §1.1, §6.1 item 3, K.12 and K.13;
  - `sources/coq-verification-table.md` and `coq/TEST_SUMMARY.md`.

  The counterexample is mechanised in the file: `cfe_nonsymmetric_loop_rotates`, in
  `CoupledFreeEnergyIsLyapunov.v` (now 26 Qed; check.sh exit 0). With a reciprocal encounter and
  a dissipative, non-symmetric loop, the player's own block has no real eigenvalue.
- **E4.** The K.4 box now states +2μ, J=μI at the origin, and a saddle at u*.
- **E5: a new bound, with derivation.** Weight decay restores the floor (coercivity). In K.4 it
  also bounds the game's iterates, by a one-step bound,
  ‖θ_{k+1}‖≤(1−η_s(μ−‖p‖R_E/T))‖θ_k‖, when μ>sup‖p‖R_E/T; in that regime the iterates go to
  the origin. Below that threshold it is open, which agrees with K.14.
  - Propagated to K.12, K.13, the Theorem 1 row, `FreeEnergyUnboundedBelow.v` (comments only;
    check.sh exit 0), TEST_SUMMARY and the verification table. The last two also stated
    "‖θ_k‖ diverge" as proved; the paper says it is not proved.
- **E6.** The slow halves are "false as stated, globally"; their reachable-set versions and the
  schedule are open.
- **E7.** The K.13 conclusion now includes Proposition 24, and names the nonlinear value channel
  as what remains.
- **E8.** K.12 lists three failure modes. Rotation is moved out of the list and given its two
  sources.
- **E9.** Definition 6 gets a precedence rule (marginal complexity over bounded chaos), so it is
  a partition. E.1's Λ≈0 claim becomes a labelled heuristic.
- **E10.** F.3 now says no spectral threshold fixes Class 4.
- **E11.** E.1 now says the two impossibilities have different reach: escape empties Block A's
  four cells, and Proposition 13 confines the F8 conjecture to m≥3.
- **E12–E15.**
  - "still life: b=p";
  - G.7's step is corrected;
  - the spliced sentence in Observation 4 is repaired;
  - Proposition 25(ii) puts coercivity before existence.
- **P2.**
  - Five §VIII history phrases removed.
  - Wrong references fixed: K.11→K.13, D/E.4→E.1, M.3 "más arriba".
  - K.4's monotonicity constants renamed ν and ς, and the explanatory note dropped.
  - The §4.5 tautology is gone; "cierran la estabilidad rápida"; "Zenón de formas" removed.
  - Two broken sentences and the glossary entry repaired.
  - The Coq line count is updated to 45662.
- **Guards.** `tests/test_paper_restated_facts.py` grows from 9 to 14 tests:
  - global-falsity claims, rotation claims and continuation ratings must carry their scope in
    the same sentence or table cell, over the paper, the verification table and TEST_SUMMARY;
  - the Coq line count is checked;
  - non-vacuity uses the exact sentences found.

  Validated against the pre-pass copies: the paper gives 4, 4 and 4 hits, the verification table
  1, 1 and 0. The first hand-read of the detectors' output found three detector artefacts
  (Lipschitz-global, the slow-game spectrum, "más lenta que"); the detectors were tightened. It
  also found two genuine hits, which were fixed: the multistable-instance sentence in K.11, and a
  verification-table row titled "la estabilidad rápida global es falsa en el juego saciado".
- **Loss audit (sentences, against the backup):** 15 lost chunks, all intended rewrites.
  `result-ids.json` was rebuilt (66 results).

## Twelfth pass (2026-10-12): contradictions and nonsense, after the eleventh-pass fixes

Scope: `manuscript/paper.md` read in full again (7369 lines). Claims that recur on other surfaces
were grepped in the verification table, `coq/TEST_SUMMARY.md`, the Coq headers and `NUCLEO.md`.
The two strongest candidates were checked against their sources (`FreeEnergyUnboundedBelow.v`,
`TwoFreedomsJointLaw.v`, `sources/umbral-rapido-lento-barrido-numerico.md`). The authoritative
run after the eleventh pass was green (977 passed). Line numbers refer to paper.md at the time of
this pass. Nothing has been edited.

Re-derived and holding: the E.3 cell counts in §6.1 item 11 (22/9/4/13; 3/8/2; marks 6/12), the
Proposition 9 algebra (tr, det, A, spiral condition), Corolario 2bis, the K.24 witnesses,
Proposition 14(v), the T* values of F.6, and the Appendix J tables against §4.6 (rates,
residues, the 7-of-8 band and the 55 % row).

The main finding: the weight-decay repair that K.4 states, and that ten other places repeat,
does not hold for the factored rules the paper actually uses. The paper's own degree law and
basin-radius law contradict it.

### P0 — contradictions a referee reaches on a first read

- **F1. Weight decay does not restore the floor for factored rules below a threshold.**
  - **The claim.** K.4 (l.3542–3548) says weight decay makes the energy coercive, so the
    sublevel sets of each player's own objective are bounded. The same claim appears in nine
    other places:
    - the Theorem 1 row of §6.4 (l.1466, twice);
    - the K.2 table (l.3869), K.5 (l.4015), K.12 (l.4821) and the K.13 table (l.4839);
    - Appendix B (l.1641: "repara la acotación casi segura");
    - the third K.14 theorem (l.5655: "el compacto de subnivel que la coercividad con weight
      decay da");
    - `FreeEnergyUnboundedBelow.v`, TEST_SUMMARY row 92 and `NUCLEO.md` (l.104, l.117).
  - **What the mechanized lemma covers.** `regularized_energy_coercive` works on
    `Freg = Fenergy(c) + mu/2·c²` along the single-factor ray W_q↦cW_q. There the valence has
    degree 1 and the penalty degree 2.
  - **What the paper's parametrization needs.** θ=(W_q,W_k) is learned jointly, so along θ↦sθ
    the valence and the penalty both have degree 2. That is k=m=2 in Proposition 23(v).
    - From α≤‖p‖R_E‖θ‖²/2: F_μ(θ) ≥ (μ−‖p‖R_E/T)‖θ‖²/2 − ln R.
    - So the energy is coercive only above μ>‖p‖R_E/T. That is the same threshold as K.4's
      one-step bound on the iterates.
    - Below it the energy is unbounded below. In the scalar instance (R=2, c=(+1,−1), T=1, on
      q=k) it equals −ln(2cosh u)+μu, which goes to −∞ for every μ<1.
  - **The paper already says so in two places.**
    - Proposition 23(i) (l.4064): every nontrivial stationary point is a saddle on the scale
      ray, "el weight decay se cancela exactamente".
    - The reduced law (l.3576): beyond u*=artanh μ, "escapa".
  - **Consequences.**
    - K.4's "por debajo de ese umbral … la acotación de los iterados sigue abierta" (l.3557)
      is false as stated: it fails from outside the basin, by the paper's own law.
    - l.3579, "con él los iterados quedan en una caja", is false below the threshold.
  - **Root fix.** State the floor as the degree law read on the value, not only on the
    curvature:
    - the floor holds iff m>k, or m=k with μ above the threshold;
    - with factored rules, one threshold governs three things at once: the floor, the iterate
      bound, and the absence of nontrivial equilibria;
    - learning A with ½μ‖A‖² (k=1, m=2) always restores the floor, which is one more reason the
      gauge parametrization is the repair.
    - Mechanize the joint-ray bound and the scalar counterexample.
    - Propagate to every surface listed above.
    - Verified by hand algebra.

- **F2. "The slow half diverges" against "not proved", and the observation cited for it is the
  fast layer.**
  - **The contradiction.** K.4 says the slow half of a.s. boundedness "es falsa" (l.3512) and
    "la mitad lenta diverge" (l.3532). Between the two, it says divergence of ‖θ_k‖ from a
    generic θ₀ "no está probado; con paso constante se observa, K.14" (l.3519–3521), and l.3525
    adds "con paso constante se observa que las reglas divergen".
  - **What the citation actually measures.** The citation chain runs K.14 → N item 1(a) →
    `sources/umbral-rapido-lento-barrido-numerico.md` (`analysis/h1_exploration.py`). That
    sweep iterates the fast recursion p_{t+1}=p_t+ηb(p_t), not the rules. The paper has no
    measurement of θ diverging.
  - **Divergence is provable in the scalar instance.** With the state fixed:
    - q̇=k tanh(qk) and k̇=q tanh(qk) give u̇=(q²+k²)tanh u;
    - so |u̇| ≥ 2|u|tanh|u|, and |u|→∞ from every θ₀ off the axes;
    - for the discrete iterates, u_{n+1} ≥ u_n(1+2η tanh u_n) for any step;
    - ‖θ‖² ≥ 2|u| then diverges.
  - **Root fix.** Replace the misattributed observation with this proof (it fits in one
    Coq lemma), and keep "unproven" for the full coupled game only. TEST_SUMMARY row 92 repeats
    "se observa con paso constante … sus reglas divergen".

- **F3. The decreasing-step sweep is described three different ways, all wrong.**
  - **The three descriptions.**
    - K.4 (l.3521): "con paso decreciente la acotación se recupera en la mayoría de los casos".
    - K.14 (l.5643–5645): "rescatan la acotación en la mayoría de los casos que divergían con
      paso constante".
    - N 1(a) (l.6841–6844): they rescue boundedness "en la gran mayoría de los casos que no se
      asentaban —ciclos, mixtas, acotadas sin clasificar—".
  - **What the source (§3) shows.**
    - The 70 re-run cases were exactly the non-divergent ones: 21 cycles, 18 mixed, 18 bounded
      unclassified, 12 multiplicity, 1 chaotic.
    - With p=1, 59 of 70 settle on multiple fixed points, and 2 become divergent (15 with
      p=0.5).
    - None of the 629 divergent cases was re-run.
    - All of it is the fast layer.
  - **What the data supports.** Decreasing steps turn oscillation into settling, they buy
    neither uniqueness nor boundedness, and the sweep says nothing about the rules. State
    that, in all three places.

- **F4. N item 10's "inverse ligature" compares a multiplier at an attractor with a gain at an
  unstable state.**
  - **The claim.** N.10 (l.7022–7041), the §6.4 row (l.1449) and the
    `TwoFreedomsJointLaw.v` header say three things:
    - the instrument ties the two freedoms "inversely", γR₀²=λ′/μ′, against |λ|²=|γ|;
    - "el signo se invierte";
    - the concavity of the linear case "no generaliza".
  - **Why it fails under the paper's own definition.** The eleventh pass defined continuation
    by destiny (E.1) and measured it by the margin 1−ρ at an identity. On that reading the two
    instances agree:
    - the instrument's margin at u* is ημ′(R₀−1)=ημ′(√(λ′/(μ′γ))−1);
    - the linear margin is 1−√γ;
    - both decrease in γ, and both are convex and increasing in L=1−γ, which is G.8's shape.
  - **Where the "inversion" comes from.** It lies between |λ| and R₀, two quantities that run
    in opposite senses by construction. A smaller multiplier means more margin; a larger gain
    means more margin.
  - **The root.** The eleventh-pass taxonomy has a gap at degenerate states.
    - The paragraph after Definition 5 (l.593–603) says "alrededor del estado degenerado vale
      la de esta definición", and that definition includes "|λ|>1 explota".
    - §4.6 (l.884) calls R₀=1 "la frontera |λ|=1 de la Definición 5".
    - But in the instrument |λ₀|>1 at the no-culture state leads to the identity u*
      (transcritical), not to an explosion.
  - **Root fix.**
    - Linearizing at a degenerate state decides only dissolution against departure. What the
      departure leads to is decided by the nonlinear terms: escape in Definition 5's linear
      ideal, an identity in the instrument.
    - Rewrite N.10 as two instances, linked by different parameters, both with more
      goal-freedom and more continuation margin on their admissible range.
    - Rewrite the §6.4 row and the Coq header comments. The algebra (one crossing point) is
      fine; the "sign inversion" reading is the defect.

### P1 — local falsehoods and inconsistencies

- **F5.** Observation 11bis (l.5473–5475) says that inside V=AC "monótono no es una clase más
  grande que gradiente —la Observación 10 ya la agota—". Proposition 24 (l.4661–4665, K.13
  table l.4858) says the opposite: the dissipative cone K+Kᵀ≺0 is open, and the gradient ray is
  one ray in it. Observation 10 classifies gradient fields, not monotone ones. Δ=AC is excluded
  because Proposition 24 covers it globally.
- **F6.** The K.13 table (l.4836) says "Falsa en instancias concretas, por dos mecanismos".
  K.12 (l.4768–4776), the §6.4 existence row and N 1(b) name three failure modes: absence,
  repulsor and multistability.
- **F7.** The §5 open-problem paragraph (l.972–977) is about two players, but says "del lado
  disipativo vale globalmente aun fuera de la rama saciada (Proposición 24)". Proposition 24 is
  for one player with given regions (§6.4 row, l.1453). For two players the paper says global
  uniqueness fails.
- **F8.** K.14 takes "compacto K⊂Θ₀" (l.5544), and Θ₀ is the set where global fast stability
  holds (l.5313). Yet K.14 is cited everywhere as conditional on local, uniform fast stability
  (l.3870, l.4011, l.6832). It should be K⊂U, the domain of the local branch.
- **F9.** E.4 (l.2170) says "el caso LQ abre tres celdas con teorema; su banda central y su caos
  siguen abiertos". But two of the three cells it opens (atractor-fijo, ciclo) are the central
  band as E.1/§4.1 now define it. It should say "su complejidad marginal y su caos".
- **F10.** Appendix B (l.1659–1676) makes two false statements about E:
  - "el caso genérico es que [E] no lo tenga [autovector real]": every odd-dimensional real
    matrix has a real eigenvector, and defective matrices are not generic;
  - "E no normal: no hay autovalor que leer directamente": non-normal square matrices have
    eigenvalues.

  The real point, already in §4.1 (l.587), is that the person is generically not an
  eigenvector.
- **F11.** §3.2, "Prescripción algorítmica (maximizar 𝓛)" (l.505–512). The loop raises v while
  γ̂<1, which drives γ̂ toward 1, that is 𝓛→0. It maximizes the net progress r(v). It does not
  maximize 𝓛, nor the "progreso neto por unidad de esfuerzo" (r/v). 𝓛 is the stopping signal,
  not the objective.

### P2 — references, notation, style

- **Contradictory counts.**
  - F.6.1 (l.2455) says "tres obstrucciones independientes, y cada una basta", then "Las tres
    juntas" (l.2466). Item (ii) covers content-blind heads only, and (iii) content-dependent
    heads only.
  - K.14 (l.5642–5646) says "ninguno de los dos teoremas" and "ninguno de los tres teoremas"
    in a single sentence.
- **Wrong reason or reading.**
  - Corollary 5 (l.6781): the Red Queen of rules "exige heterogeneidad (A≠0, Corolario 3)".
    But A≠0 also holds at α=β. What needs heterogeneity is RR2 itself (β−α≥2, Proposition
    9(iv)).
  - Glossary entry for Red Queen (l.2819): "γ>1: la brecha no se cierra". §3.1 says "cierra
    más lento o se abre".
- **Notation.** Observation 11 (l.5275) writes φ=−𝓕/T, which mixes conventions: Definition 7
  uses 𝓕=−ln Z. Observation 11 also writes ln Z(W_q p) with T inside Z, while Proposition 24
  writes ln Z(W_q p/T).
- **Overstated or narrowed statements.**
  - §4.4 (l.794) calls Λ "el análogo local de |λ|=1"; Λ is asymptotic (§4.3, l.722).
  - K.13 (l.5107): "queda reducido a las familias no lineales y al acoplamiento no recíproco"
    omits the live EMA copies, named three lines earlier.
  - Proposition 22(iii) (l.5417): at T=σ_min the transversal form is only semidefinite, so the
    state is neutral, not stable.
  - K.1 (l.3820): "min Re λ=0 (i.e., tr S_J=0, det J>0)" holds at m=2 only.
- **Missing scope or category errors.**
  - §6.1 item 3(a) (l.1054): "El par converge globalmente" lacks "con los dos lazos
    disipativos".
  - §6.1 item 7 (l.1124): "la acotación de la trayectoria de reglas no tiene piso" is a
    category error. After F1/F2: the energy has no floor, and the trajectory diverges in the
    scalar instance.

### Recommended order

1. F1 and F2 as one root-cause rewrite:
   - the degree law governs the floor;
   - one threshold covers the floor, the iterate bound and the absence of nontrivial
     equilibria;
   - divergence of the scalar instance is proved, not "observed";
   - mechanize the joint-ray coercivity bound and the scalar divergence;
   - propagate to K.2, K.4, K.5, K.12, K.13, K.14, Appendix B, §5, §6.1, §6.4,
     `FreeEnergyUnboundedBelow.v`, TEST_SUMMARY, the verification table, `NUCLEO.md` and the
     memory note.

   F3 goes with it, since it is the same paragraph's evidence.
2. F4: the degenerate-state reading (paragraph after Definition 5, §4.6), then N.10, the §6.4
   row and the `TwoFreedomsJointLaw.v` comments.
3. F5–F11, then P2.
4. Guards:
   - a "floor" or "coercive" claim must name the threshold or the single-factor ray;
   - "rescatan la acotación" must not appear;
   - an "inverse"/"sign flips" claim about the two freedoms must name the reading.

### Twelfth-pass fixes (2026-10-12)

- **F1, F2.** Root fix in Coq: `WeightDecayFloorThreshold.v` (17 `Qed`, 0 `Admitted`).
  - On the joint ray the floor exists iff μ exceeds the valence coefficient. Uniformly that is
    μ>‖p‖R_E/T, the K.4 one-step threshold.
  - Scalar instance: no floor for μ<1; the K.4 one-step bound; the escape identity
    q′k′−qk(1+η(t−μ))²=ηt(1−ημ)(q−k)²; escape from outside |u|<artanh μ for any step; divergence
    from every start off the axes at μ=0; existence of u* in closed form (closes the ∅ in
    `WeightDecaySetsTheBasinRadius.v`); no nontrivial equilibrium for μ≥1.
  - The paper now states one threshold for three things (floor, iterates, nontrivial
    equilibria), together with the price: above it the iterates go to the null rule. Learning A
    with ½μ‖A‖² has a floor for every μ>0.
  - Propagated to Proposition 23(v), K.4, K.2, K.5, K.12, K.13, K.14, §6.1, §6.4 (Theorem 1 and
    Proposition 23 rows), the falsifiability table, the `FreeEnergyUnboundedBelow.v` header,
    TEST_SUMMARY, the verification table and NUCLEO.
- **F3.** The cause was in the sweep, not only in the prose.
  - `analysis/h1_exploration.py` seeded with salted `hash()`, so runs were not reproducible. The
    schedule phase also regenerated the starts.
  - Its classifier called any trajectory whose decaying step had died a "fixed point" or a
    "cycle".
  - Fixed: crc32 seeds, the same field and starts reused, and a fixed point now requires
    ‖b(p)‖<10⁻²; a trajectory under a decaying step that has stopped moving without b(p)≈0 is
    labelled "stalled".
  - Re-run: with p=1, 270/294 and 3410/3726 starts end stalled away from any fixed point; no
    case reaches a unique fixed point. Decreasing steps buy stillness, not settling.
  - The source note, the tracking note, K.4, K.14 and N 1(a) were rewritten.
  - `tests/test_floor_and_reading_claims.py` guards the classifier, the seeds and the wording;
    the classifier check was verified to fail on the old criterion.
- **F4.** Fixed in four places:
  - Degenerate-state reading (after Definition 5, §4.6): |λ|>1 means leaving the void, and the
    nonlinear terms decide what follows.
  - N.10: the inverse ligature is replaced by the margin reading, under which both instances
    agree.
  - `TwoFreedomsJointLaw.v`: `logistic_slope_at_the_identity`, `margin_in_terms_of_gamma`,
    `effort_buys_goal_freedom_and_margin`, `linear_margin_decreasing`; the old payload theorem
    is renamed `effort_lowers_gamma_and_raises_R0`.
  - The §6.4 row, TEST_SUMMARY and the verification table.
- **F5–F11 and P2.** All applied as described above.
- **Not done:** the start-scale robustness table in the sweep note has no script phase. It is
  now marked as not regenerated.

## Thirteenth pass (2026-10-12): contradictions and nonsense, after the twelfth-pass fixes

Scope: `manuscript/paper.md` read in full again (7446 lines), plus spot checks of `coq/TEST_SUMMARY.md`,
`sources/coq-verification-table.md` and the Coq headers for the claims that recur there. Nothing has
been edited. Line numbers are approximate; they refer to paper.md at the time of this pass.

### P0

- **G1. K.4's small-gain section says two things the contraction itself gives are missing.**
  - **The claim.** K.4 (l.~3380–3400, "qué NO cerraba esa vía… La causa común es la norma") and
    the "Una definición, cuatro lecturas" table ("máximo por bloques: … existencia ∅; EDO ∅") say
    two things are missing from the max-norm route: existence of the fixed point, and stability of
    the ODE. Both are attributed to the norm.
  - **The repeat.** l.~3665 restates it: "la estabilidad asintótica global de la EDO no se deriva
    de la contracción del mapa".
  - **Why it is wrong.**
    - `coupled_strict_contraction` (`CoupledSmallGain.v`) is a *global* contraction of R² in the
      max norm, for all (p,e). Banach's theorem then gives existence, and K.3 already mechanizes a
      Banach combinator.
    - ‖DF‖∞ ≤ q < 1 gives the logarithmic norm μ∞(DF−I) ≤ q−1 < 0, so the ODE ẋ = F(x)−x
      contracts in the same norm. Appendix B cites exactly this tool (Dahlquist, Lozinskii).
    - K.3's own Banach lemma (iii) derives ODE stability from the map's contraction.
  - **What is real.** Only the first item (the frozen EMA copies; rows that sum to one) is a
    genuine limit of the norm. The other two are a missing mechanization assembly, not a
    mathematical gap.
- **G2. The existence of u\* is ⊢ in K.4 but still ∅ in three tables.**
  - K.4 now marks the existence of u\* as ⊢ (closed form, `the_basin_radius_exists`).
  - Three surfaces still say "∅: la existencia de u\* (pide valor intermedio)":
    - the §6.4 row "Ley reducida del observable y radio de la cuenca";
    - TEST_SUMMARY row 96 (`WeightDecaySetsTheBasinRadius.v`);
    - that file's own header.
  - It is the retraction-must-reach-every-table pattern again; the twelfth pass missed it.
- **G3. The K.12 "una función, dos escalas" table contradicts Proposition 23(v).**
  - **The table.** The row "Lenta, rayo de escala" says "silla; reparada syss m>k (Proposición
    23(v))".
  - **The source.** Proposition 23(v) says m>k is *necessary, not sufficient*. The exact
    criterion is (m−k)T⟨α⟩ > k·Var.
- **G4. K.14 calls ḡ a gradient in the LQ case, which K.2, K.5 and Proposition 9 deny.**
  - **The claim.** K.14, limit 2, says "valioso en el caso LQ/rama saciada, donde ḡ es un
    gradiente".
  - **The contradiction.** K.2 (table) and K.5 say that in LQ ḡ = Jθ, with J not symmetric, "no es
    el gradiente de ninguna función escalar". Proposition 9 gives J = H+Σ with Σ ≠ 0.
  - **Also unsupported.** Nothing establishes that the slow field on the satiated branch is a
    gradient.

### P1

- **G5. Definition 8 restricts stationaries to Θ₀.** It defines the stationaries as θ\* ∈ Θ₀,
  which is the *global* fast-stability set. Theorem 1 and Lemma 2 need only the local branch. This
  is the same defect as F8, which was fixed in K.14, one level up.
- **G6. Appendix B and the floor guard.**
  - Appendix B (l.~1653) says weight decay "**repara** la acotación casi segura" with no
    threshold.
  - The twelfth-pass floor guard (`tests/test_floor_and_reading_claims.py`) misses it, because
    its regex only matches "restaura" and "devuelve".
- **G7. K.2 lists a refuted hypothesis as open.**
  - **The claim.** K.2, "Interpretación de Lewin preservada", lists "la acotación casi segura"
    among the softmax *open problems*.
  - **The record.** K.4 and the K.2 table itself say the fast half is ⊢ and the slow half is
    refuted.
- **G8. §5 calls a two-player row one-player.** The falsifiability table says the "Sin medir"
  group rows "son todas de un jugador". That group includes Corollary 2, the slow LQ cycle of two
  players, which H.4 itself pitches as "cualquier sistema de dos agentes".
- **G9. §6.1 item 2 conditions the Appendix J ligature on alignment.**
  - **The claim.** It says the Appendix J ligature is "condicional a alineación (Apéndice N,
    ítem 10; §4.4, Ap. B.4)".
  - **Why that is wrong.** The joint law γR₀² = λ′/μ′ is a closed-form identity of the
    instrument. Alignment conditions B.4's separate claim that the rate lies in the spectrum.
- **G10. K.12, "Dos resultados negativos", understates the refutation.** It says both slow
  halves are refuted "sin weight decay". With factored rules the a.s. boundedness also fails with
  weight decay below the threshold (⊢ in the scalar instance).
- **G11. After Observation 8 the sentence has codimension backwards.** It says the instability of
  V = C "no es un hecho de codimensión cero: persiste en una bola abierta". A fact that holds on an
  open ball *is* codimension zero. The intended reading is "no es de codimensión positiva" (not an
  isolated point).

### P2

- **Misplaced references.**
  - The §6.4 row for Proposition 23 says "(fila propia abajo)", but the 23(vi) row sits *above*
    it.
  - The §4 intro maps sections wrongly. It has "caso lineal completo (§4.2–4.3) y sus límites
    (§4.4)"; in fact §4.3 is the general linearized criterion with its limits, and §4.4 is the
    asymmetry.
- **History narration (§VIII).**
  - §6.4 intro: "(estaba escrito como `Hypothesis`… se hizo explícito)".
  - §6.4 Proposition 9 row: "antes ese lema sólo daba tr J<0".
  - N 11(a): "la librería… que faltaba se construyó".
- **Wording that overclaims or misdescribes.**
  - F.5: "Cuatro remedios distintos…, un límite cada vez más duro". The fourth limit (bugs, a
    consequence of irreducibility) is not harder than the third (undecidability).
  - Glossary, "Opponent shaping / LOLA / *consensus optimization* / SGA": the entry says "Tres
    familias" for four names, and credits consensus optimization with the opponent-response term.
    It adds the gradient of ½‖field‖².
  - §6.1 item 7, "Cuatro refutaciones", omits the slow global-Lipschitz refutation, which K.4
    treats as the twin of the a.s. one.
- **Claims that contradict their own evidence or range.**
  - K.13 delay paragraph: "Lo que sigue sin probar: … si el margen es también necesario (no lo
    es: …)" calls the question unproven and then answers it from measurements.
  - K.4 (l.~3651): "(1−τ)²+τ² < 1" is used for "todo τ" with 0 < τ ≤ 1, but it equals 1 at τ = 1.

### Recommended order

1. **G1.**
   - Mechanize the Banach existence and the logarithmic-norm ODE contraction for the
     small-gain pair (both are short).
   - Rewrite K.4's "three things" paragraph and the norm table so that only the EMA-copy
     obstruction is attributed to the norm.
   - Remove "no se deriva" in both places.
2. **G2 and G3–G4:** one propagation batch through §6.4, TEST_SUMMARY and the Coq header.
   - Extend the floor guard to "repara" (G6).
   - Add a guard that fails when a row marked ∅ names a lemma that exists elsewhere with Qed, or
     at least when a "pide valor intermedio" or "∅ la existencia" phrase coexists with a ⊢ claim
     for the same object.
3. **G5–G11, then P2.**

### Thirteenth-pass fixes (2026-10-12)

- **G1.**
  - New Coq file `SmallGainExistenceAndFlow.v` (18 `Qed`, 0 `Admitted`, only the standard Reals
    axioms).
  - `small_gain_fixed_point_exists_unique` proves existence and uniqueness by Banach on the
    iterate: the k-th iterate contracts with factor q^k in the max norm, and since
    d∞² ≤ ‖·‖² ≤ 2d∞² on R², it is a Euclidean contraction once q^k < 1/2. The project's own
    Banach theorem gives its fixed point, which is also a fixed point of F.
  - `euler_step_contracts_toward_fixed_point` and `dini_bound` prove the logarithmic-norm flow
    inequality.
  - K.4 is rewritten: the route closes all three clauses on the pair, and only the EMA-copy
    obstruction is attributed to the norm. The rewrite also covers the norm table, the "no se
    deriva" sentence, the §6.4 Definition 7 row, TEST_SUMMARY (CoupledSmallGain,
    LyapunovGlobalStability, MonotoneGameClosesH1OnBall, plus a new row) and the verification
    table.
- **G2.** The existence of u\* is updated in the §6.4 row (which also gains the off-slice escape
  and the floor threshold), in TEST_SUMMARY row 96 and in the `WeightDecaySetsTheBasinRadius.v`
  header.
- **G3–G11 and the P2 list.** All applied as described in the thirteenth-pass findings. On G5,
  Definition 8 now assumes only local fast stability.
- **Guard.** `tests/test_floor_and_reading_claims.py` now bans the five retracted phrasings and
  detects "repara la acotación".
  - It is verified non-vacuous: run against the pre-pass backup of paper.md, it reports all five.
  - It now also scans the `WeightDecaySetsTheBasinRadius.v` header.
- **Counts.** 211 theories, and 93 files with `Hypothesis`. Updated in CLAUDE.md, AGENTS.md,
  README and §6.4.
- **Authoritative run.** `LIBERTAD_REQUIRE_COQ=1 LIBERTAD_REQUIRE_LIFEGPT=1 pytest tests/` gave 986
  passed, exit 0. That was after fixing two WASM-only failures in the new files:
  - `Nat.iter_succ_r` is missing from the jsCoq standard library; it is replaced by a local
    induction.
  - Importing `AttentionNonExpansive` produced a duplicate `battn`, because `check.sh` inlines
    dependencies; the import is replaced by a local proof of |tanh| < 1.

## Fourteenth pass (2026-10-13): contradictions and nonsense, after the thirteenth-pass fixes

Scope:
- **Mechanical checks over the whole paper.**
  - Every cited Definition, Proposition, Observation, Corollary, Lemma, Theorem and Fact exists.
  - Every cited appendix section and § exists; the only unresolved ones are external, e.g.
    Kuznetsov §3.4.
  - All roughly 150 cited authors are in the reference list.
  - The repeated counts agree wherever they recur (7/24, 4/24, 24/24, 144/144, 13/13, 18 crossings,
    96/17 heads, 0/24 connectome runs).
- **Re-read.** The regions rewritten in passes 12–13 (K.4, Proposition 23(v), N.10, §4.1, §6.4
  rows), plus the §6.4 rows not read in full before.
- **Authoritative run before this pass.** 986 passed, exit 0.

Nothing has been edited.

### P0

- **H1. Several places say no stationary point is hyperbolic, Nash miope, or an instance of
  Theorem 1(i), but the origin is all three.**
  - **The claims.**
    - §1.1 (l.~125): "ningún estacionario es Nash miope, y a d≥2 ninguno es siquiera
      hiperbólico".
    - §4.5 (l.~847): "ningún estacionario es Nash miope".
    - §6.2 (l.~1270): "el teorema de MRS no se aplica a ningún punto… ningún estacionario es
      hiperbólico".
    - Proposition 23(iii): "el Teorema 1(i) **no se aplica nunca** con reglas factorizadas —con o
      sin weight decay—".
  - **The paper's own record.**
    - The §6.4 Theorem 1 row and the Appendix K intro say that with weight decay, at the origin,
      J = μI, κ₀ = μ > 0 and Theorem 1(i) **applies**.
    - After the twelfth-pass fix, K.4 says the iterates **go to** the origin above the threshold.
  - **Why the origin qualifies.** At a fixed point of F with W_v injective, ⟨e⟩_w = 0. Then the
    mean valence vanishes and F^μ = −ln R + μ‖θ‖²/2 − O(‖θ‖⁴) near θ = 0. So the origin is a
    strict Nash miope and hyperbolic for every d, not only in the scalar instance where the intro
    states it.
  - **What is fine.** Proposition 23's title and §6.1 item 3(c) correctly say "no trivial"; the
    four sentences above drop the qualifier.
  - **Root fix.**
    - Say "ningún estacionario **no trivial**" in all four places, and state the origin as the
      trivial, mechanizable instance (J = μI at fixed points of F, general d).
    - Re-word the "repair" as the condition for a **nontrivial** (attending) rule to be an
      instance.
    - Mechanize J(0) = μI at a fixed point of F with W_v injective.

### P1

- **H2. The §6.4 row for Observations 11 and 11bis counts a proved fact as imported.** It lists
  "la existencia del minimizador único" among three imported links. The existence row of §6.4 and
  N 1(b) say existence and uniqueness, under the same two geometric hypotheses, are **proved** in
  the native block (only the WASM file keeps them as `Hypothesis`).
- **H3. K.4 conflates two norms.** It calls μ∞(DF−I) ≤ q−1 "el mismo objeto que el Apéndice B
  llama reactividad". Appendix B's reactivity is the **Euclidean** logarithmic norm
  λ_max(½(A+Aᵀ)); the max-norm version is the same construction in another norm, not the same
  object.
- **H4. §1.1 lists only two of the three failure modes.** Its list of how global fast stability
  fails (an open neighbourhood of V = C, R = 2, multistability) omits **absence** of an
  equilibrium. That is the third mode in K.12, K.13, §6.4 and N 1(b).

### P2

- **Garbled.** The §6.4 Appendix K.14 row says "la existencia de la solución de la EDO lenta sigue
  importada, que son las tres hipótesis uniformes mismas".
- **Overstated.** K.4 says "suficiente y nunca necesaria"; it means "suficiente, no necesaria".
- **Ambiguous.** N.10 says "Las dos instancias dicen lo mismo" when three cases are in play (the
  linear case, the satiated game and the instrument). The sentence compares the linear case with
  the instrument.
- **Provenance note in the bibliography.** Reference 174 (Wolfram 2026, "Towards a theory of
  bugs") carries "verificado por búsqueda indirecta, no por fetch directo".

### Recommended order

1. H1: qualify the four sentences, state and mechanize the trivial instance at general d, and add
   a guard that a "ningún estacionario" claim about factored rules must say "no trivial".
2. H2–H4.
3. P2.

### Fourteenth-pass fixes (2026-10-13)

- **H1.**
  - New Coq file `WeightDecayOriginIsTheTrivialInstance.v` (10 `Qed`, 0 `Admitted`; passes
    native `coqc` and the WASM checker `check.sh`). In general d it reuses
    `fixed_point_of_F_freezes_the_slow_game`:
    - `reg_field_is_mu_theta_at_fixed_points`: the regularized field is exactly μθ at fixed points
      of F with W_v injective;
    - `reg_stationary_is_the_origin`: the only stationary point is the null rule;
    - `reg_field_is_linear_on_the_branch`: J = μI along any branch of fixed points.
  - Strict Nash miope at the null rule: `lse_le_log_count_plus_square` and
    `origin_is_strict_local_min`. The centring of the valences and the bilinear bound enter as
    hypotheses on the numbers, and §6.4 says so.
  - "no trivial" is restored in §1.1, §4.5, §6.1 item 3, §6.2, Proposition 23(iii), the Theorem 1
    scope paragraph and K.11, with the trivial instance named. The K intro now says J = μI holds
    in every dimension, not only in the scalar instance.
  - The new result is added to the §6.4 Proposition 23 row, to TEST_SUMMARY and to the
    verification table.
- **H2–H4.**
  - The Observation 11/11bis row now says existence is proved in the native block; only the WASM
    file keeps it as a `Hypothesis`.
  - The logarithmic norm is described as the max-norm version of Appendix B's reactivity.
  - §1.1 now lists all three failure modes.
- **P2.**
  - The K.14 §6.4 row is rewritten.
  - "nunca necesaria" becomes "no necesaria".
  - N.10 now names the linear case and the instrument.
  - Reference 174 was fetched directly and confirmed (title, author, 21 July 2026, the claim
    cited); its process note is removed.
- **Guard.** `tests/test_floor_and_reading_claims.py` now requires every "ningún estacionario …
  Nash/hiperbólico" sentence to say "no trivial", and bans the two "no se aplica" phrasings. It is
  verified non-vacuous: it reports all five old sentences in the pre-pass text.
- **Counts.** 212 theories, 46664 lines, 94 files with `Hypothesis`.
- **Authoritative run** (`LIBERTAD_REQUIRE_COQ=1 LIBERTAD_REQUIRE_LIFEGPT=1 pytest tests/`, cold
  native build and WASM `check.sh` on all 212 theories): 990 passed, 0 failed, 0 skipped, exit 0.

## Fifteenth pass (2026-10-13): contradictions and nonsense, after the fourteenth-pass fixes

Scope:
- **Read front to back:** the body (§1–§7) and Appendices A, B, J, K (intro, K.4 opening, K.1, K.6,
  K.7, K.8, K.10–K.14) and N.
- **Recomputed:** every number in the J tables (R₀, rate, rate deviation, phase cut-offs) and the
  E.3 cell counts quoted in §6.1 item 11. All of them agree.
- **Checked in Coq files and by computation** where a finding depends on them.

Nothing has been edited.

### P0

- **I1. The null rule is called an instance of Theorem 1(i) on F, but Theorem 1's own hypothesis
  was never checked there, and it usually fails.** Pass 14 introduced this.
  - **The hypothesis.** Theorem 1 requires local fast stability: ρ(D_xF) < 1 on a branch of fixed
    points.
  - **Why it fails at θ = 0.**
    - Attention is uniform, so each player's behaviour depends only on the other player's state
      (through the region it reads).
    - Each (p, p') block keeps its consensus direction (eigenvalue 1, Observation 5ter), and the
      two consensus modes are coupled only across players.
    - In the scalar case, with c_X = ηW_vˣ/R, the characteristic polynomial is
      χ(z) = (z−1)²(z−1+λ′+β_P)(z−1+μ′+β_E) − c_P c_E (z−1+β_P)(z−1+β_E).
      It was checked against det(zI − D_xF) to 1e-13 on 2000 random draws.
    - So χ(1) = −c_P c_E β_P β_E.
      - If c_P c_E > 0, χ has a real root greater than 1, so ρ > 1.
      - If c_P c_E = 0, 1 is a root.
  - **Numerical check (general d).** 20 000 random draws with d ≤ 3, R ≤ 5 and η ≤ 0.05:
    - When spec(W_vᴾW_vᴱ) is real and negative, ρ < 1 in 3900 of 4455 draws.
    - Otherwise, ρ < 1 in 0 of 15 545 draws.
    - With the K.6 parameters and random W_v, about 15 % of draws are fast stable.
  - **What it means.** The trivial instance exists only for an opposite-sign cross value loop. It is
    not "in every dimension, with any parametrization".
  - **Where the claim appears.**
    - §1.1 (l.127–128), §6.1 item 3 (l.1085), §6.2 (l.1274–1275).
    - K intro (l.3255–3259), K.7 (l.4375–4377), K.11 (l.4811–4813).
    - Proposition 23(iii) (l.4138–4139).
    - The §6.4 Theorem 1 row and the "instancia trivial" sentence of the Proposition 23 row.
  - **What is fine.** `WeightDecayOriginIsTheTrivialInstance.v` is correct: it proves J = μI *on
    any branch of fixed points*. The error is only in the prose that turns this into "Theorem 1(i)
    applies".
  - **Root fix.**
    - Mechanize the scalar dichotomy: c_P c_E > 0 ⇒ ρ > 1, and c_P c_E = 0 ⇒ 1 ∈ spec.
    - Exhibit one rational witness with c_P c_E < 0 and ρ < 1.
    - State the trivial instance as conditional on the null rule's fast stability, naming the
      necessary sign condition.
    - Add a guard against "the null rule … Theorem 1(i) applies" without that condition.

- **I2. "Only stationary point" and "the nontrivial equilibrium" sit in one sentence about two
  different objects.**
  - **The sentence.** The K intro (l.3256–3260) says that on F with W_v injective "el único
    estacionario es el origen", and in the next clause "en el equilibrio no trivial queda una silla,
    la frontera de la cuenca".
  - **Where u* actually lives.** That u* is the reduced scalar instance (R = 2, c = (+1, −1), T = 1)
    with the fast state *held fixed off equilibrium*: ⟨e⟩_w = tanh(·) ≠ 0 there, which is not a
    fixed point of F. On F with W_v injective and weight decay, no nontrivial stationary point
    exists at all.
  - **Same conflation elsewhere.** The §6.4 Theorem 1 row ("en el equilibrio no trivial u⋆ … una
    silla") and Appendix B (l.1659–1661).
  - **Root fix.** Name the object at each site: the slow field at a frozen, non-equilibrium fast
    state (the reduced pair) versus the slow field on F's fixed points.

### P1

- **I3. "Frozen / J = 0 / no dynamics" is stated for F without the unregularized scope.**
  - **The problem.** The paper itself proves J = μI on F's fixed points once weight decay is on.
    There the game part of the field vanishes and the slow flow is pure decay toward the null rule.
    That flow is neither "J = 0" nor "frozen".
  - **The sites.**
    - §1.1 (l.121–123), §4.5 (l.841–845), §6.1 item 3(a) (l.1059–1060).
    - §6.2 (l.1279–1281): "«ρ(D_xF)<1» y «J≠0» no valen nunca a la vez", false with weight decay
      whenever the null rule is fast stable (see I1).
    - K intro (l.3263–3264), K.12 (l.4894–4895), N 1(c) (l.7008).
  - **What is fine.** K.1 itself scopes the dichotomy to "−ln Z" (l.3860).
  - **Root fix.** State the result as "the game part of the slow field vanishes". Without a penalty
    that gives J = 0; with weight decay it gives J = μI and pure decay.

- **I4. Two unqualified no-instance claims survive the pass-14 guard.**
  - **The claims.**
    - §6.1 item 3 (l.1088–1089): "con *weight decay* ordinario ninguna regla que sea producto de
      k≥2 matrices aprendidas tiene Nash miope". The §6.4 row says the null rule is a strict Nash
      miope.
    - K.1 (l.3869–3870): "reglas A=W_qᵀW_k —las únicas con las que el Teorema 1(i) tiene
      instancia".
  - **Why the guard missed them.** Its regex only knows "ningún estacionario|equilibrio".
  - **Root fix.** Qualify both with "no trivial" and widen the guard's vocabulary ("ninguna regla",
    "las únicas").

- **I5. A quantifier slip on Proposition 24.**
  - **The claim.** Several places say that *with the regions given*, global fast stability holds
    **iff** K = W_qW_v is dissipative.
  - **What Proposition 24 proves.**
    - (i) dissipative ⇒ stable.
    - (ii) K + Kᵀ ≻ 0 ⇒ never approaches.
    - (iii) the converse is over configurations: some region configuration is unstable.
    - For given regions and indefinite K, nothing is proved either way. "Iff" holds only uniformly
      over configurations, which is how (iii) itself words it.
  - **The sites.** §1.1 (l.119), K.12 table (l.4836), K.13 hypothesis table (l.4917), N 1(b)
    (l.6991–6993).

- **I6. The claim "Baillon–Haddad cocoercivity is no longer imported" is false as written.**
  - **What the files do.** `SatiatedCocoercivityDischarge.v` proves *nonexpansiveness* for the
    concrete satiated field in a parallel chain. The convergence theorem `satiated_branch_converges`
    (`BaillonHaddadSatiatedConvergence.v`) still takes `Hypothesis cocoercive_gradient`, and no
    file composes the two (checked by grep).
  - **The contradiction.** The §6.4 intro (l.1443) lists Baillon–Haddad cocoercivity among the
    imported hypotheses. The Observation 11/11bis row says it is not imported, and its count of
    "tres" links omits it.
  - **Root fix.** Compose the discharge into the convergence theorem (instantiate its section with
    the concrete gradient). Then both texts become true.

- **I7. K.12 applies its own "imported step" criterion unevenly.**
  - **The criterion.** Theorem 1(ii) is filed as "con un paso importado" (Khalil, linearization).
  - **The exceptions.** Lemma 2 (implicit-function theorem, "en prosa importando función
    implícita" per K.14) and Theorem 1(i) (existence of a Lyapunov P ≻ 0, which §6.4 lists as
    imported) are filed as "autocontenido".

### P2

- **Concavity restriction dropped.** N.10 says "estrictamente cóncava en L" without G.8's
  restriction γ ∈ [0, 1); √|γ| has a cusp at γ = 0.
- **Item count.** N says "Los cinco que siguen son semillas", but seven items follow (5–11), and
  items 10 and 11 are not seeds.
- **Two measurements conflated.** §4.6 says "0,3 % a norma baja sobre seis semillas". J reports
  0.2–0.3 % deviation at low norm and, separately, that six seeds fall on the spectrum.
- **Three numbers for one quantity.** B.4 gives the multiplier agreement as "10⁻⁴", while §4.6, §5
  and J give 3×10⁻⁵ (and ≤ 9×10⁻⁵ for the established-state residual).
- **Mark contradicts status.** §6.1 item 2 marks "Apéndice J, ⊢", while §4.6 and §6.3 say J is
  evidence, not theorem. The ⊢ belongs to the instrument's mechanized identities.
- **Missing hypothesis.** Proposition 25(iv) assumes only symmetric K_X; its proof also needs
  −K_X ≻ 0, which only (ii) states.
- **Status understated.** The §6.4 Proposition 24 row calls the converse (iii) "comprobada
  numéricamente". K.13 gives a prose proof, so it is proved in prose and not mechanized.

### Recommended order

1. I1: mechanize the null-rule fast-stability dichotomy, condition the trivial instance on it, and
   add the guard.
2. I2–I4, which are the same scope repair.
3. I5, I6 (Coq composition), I7.
4. P2.

### Fifteenth-pass fixes (2026-10-13)

- **I1, root fix in Coq.** New file `NullRuleFastStability.v` (17 Qed; native `coqc` and WASM
  `check.sh`; no project axiom, only the stdlib's Reals axioms).
  - **Why the structure is special.** At θ = 0, F is affine and each player answers only the
    other's state.
  - **What it proves.**
    - The scalar characteristic polynomial satisfies χ(1) = −c_P c_E β_P β_E.
    - Every root has an explicit eigenvector, and the orbit along it is z^t v.
    - `same_sign_value_loop_expands`: c_P c_E > 0 gives a real root z > 1 (IVT).
    - `no_value_loop_leaves_a_neutral_direction`: c_P c_E = 0 gives eigenvalue 1.
    - `opposite_value_loop_can_be_fast_stable`: an integer Lyapunov matrix with rational LDLᵀ
      certificates gives ‖M^t x‖² ≤ 46 (91/92)^t ‖x‖².
  - **General d.** `analysis/null_rule_fast_stability.py` regenerates the 20 000-draw census:
    - 0 of 14 249 draws are fast stable when some eigenvalue of W_vᴾW_vᴱ has Re ≥ 0;
    - 3885 of 4456 when the spectrum is real negative;
    - 2 of 1295 when it has a complex left pair.
  - **Correction to the review itself.** The review's "only when the spectrum is real negative"
    was false. A second seed found a fast-stable draw with a complex left pair (eigenvalues
    −2.13 ± 0.04i). The guard test that ran the census is what caught it; the claim is now about
    the open left half-plane.
  - **Paper.** The trivial instance is stated as conditional on fast stability at the null rule:
    - §1.1, §6.1 item 3, §6.2, K intro, Proposition 23(iii), K.7, K.11 and K.4 ("los iterados van
      a la regla nula").
    - A new K.6 paragraph, "La regla nula, y por qué su estabilidad rápida no es gratis", gives the
      polynomial, the dichotomy, the witness and the census.
    - The §6.4 Proposition 23 and Theorem 1 rows are updated.
- **I2.** At each site, the scalar instance is now named as "estado rápido fijo, fuera del
  equilibrio rápido" (K intro, §6.4 Theorem 1 row, Appendix B). The same sites say that on F's
  fixed points u* does not exist.
- **I3.** "Frozen / J = 0" is scoped to −ln Z at every site, and the weight-decay reading
  (J = μI, pure decay to the null rule) is added: §1.1, §4.5, §6.1(a), §6.2, K intro, K.11, K.12,
  N 1(c), and the §6.4 K.1 row.
- **I4.** The two sentences now say "no nula" (§6.1) and "no trivial" (K.1). The guard bans both
  old wordings.
- **I5.** Proposition 24's "iff" is now over all region configurations. For given regions the
  statement is "if dissipative". Fixed in §1.1, the K.12 table, the K.13 hypothesis row and
  N 1(b).
- **I6, root fix in Coq.** `BaillonHaddadSatiatedConvergence.v` now imports the satiated-field
  chain instead of redefining its five identical vector primitives.
  - New section 2b, `satiated_branch_converges_real_field`, instantiates the convergence theorem
    with the concrete gradient and the proved `satiated_cocoercive`.
  - Print Assumptions: only `opial_convergence` and the stdlib's Reals axioms. Existence of the
    fixed point remains a section hypothesis.
  - `_CoqProject` moves the file after `SatiatedDescentLemma.v`. The duplicate-name registry drops
    the file from the five owner lists.
  - §6.4: the intro's list of imported hypotheses and the Observation 11/11bis row now match the
    files.
- **I7.** Lemma 2 moves to "con un paso importado" (implicit-function theorem), next to
  Theorem 1(ii). Theorem 1(i) stays self-contained: K.17 constructs P.
- **P2.**
  - The N.10 concavity is restricted to γ ∈ [0, 1).
  - The N seed count now reads "5–9", with 10–11 named as partial results.
  - §4.6 separates the 0.2–0.3 % figure from the six seeds.
  - B.4 gives the multiplier agreement as 3×10⁻⁵.
  - §6.1 item 2 marks the instrument's identities, not Appendix J.
  - Proposition 25(iv) now states the dissipative hypothesis.
  - The §6.4 Proposition 24 row says the converse is proved in prose.
- **Guards.** `tests/test_floor_and_reading_claims.py` (11 tests):
  - Five new banned phrases. Each one is present in the pre-pass text, except "satisface
    cualquier parametrización" before the line-break fix.
  - A detector for null-rule or origin "Theorem 1(i) applies" claims without a fast-stability
    qualifier. It flags 2 sentences in the old text and 0 in the new.
  - The census test, run on two seeds.
  - The χ = det identity.
  - A check that the "ya no se importa" claim has its Coq composition.
- **Counts and registry.** 213 theories and 47026 lines (paper §6.4, CLAUDE.md = AGENTS.md,
  README). `result-ids.json` was regenerated.
- **Loss audit** against the pre-pass paper: 0 lost sentences.
- **Authoritative run** (`LIBERTAD_REQUIRE_COQ=1 LIBERTAD_REQUIRE_LIFEGPT=1 pytest tests/`): 996
  passed, 0 failed, 0 skipped, exit 0. One wording edit in the new K.6 paragraph landed during the
  run; the paper guards, the health guards and the registry check were re-run after it, and they pass.

## Sixteenth pass (2026-10-13): contradictions and nonsense, after the fifteenth-pass fixes

Scope:
- **Appendices the fifteenth pass did not read:** C, D, E, F, G, H, I, L and M, plus the second
  half of K.13 (Observation 16 through the closing map).
- **Re-read:** last pass's edits.
- **Recomputed:**
  - T* for n = 3 and n = 9 (F.6);
  - the E.3 cell counts;
  - the LifeGPT ablation mean and SD;
  - the delayed-loop witness 9/10 + 6/10·i (|λ|² = 1.17);
  - Proposition 14(v)'s three determinants;
  - Proposition 16(iii)'s threshold;
  - Proposition 18's series.

  All agree.

Nothing has been edited.

### P1

- **J1. The open link of Proposition 21(iii) is described with a statement that is already proved,
  and the link that is actually missing is close to trivial.**
  - **What the paper says.** In five places the paper names "el paso combinatorio de (iii): existe
    un vecindario minoritario, es decir que la media no puede tener signo opuesto a todos los
    valores salvo que sean unánimes" as the only thing keeping Proposition 21 (and Corollary 6)
    at ◐:
    - the §6.4 Proposition 21 row;
    - L.4 (proof and two remarks);
    - N 11(a);
    - the N 11 prescription, which makes it "el blanco concreto".
  - **What the files say.** `MeanCannotOpposeEveryValue.v` proves the glossed statement, for the
    real cube expectation. Its own header warns that this is not the missing step: that step
    indexes over neighbourhoods i*, not cube points. The header calls it "casi inmediato una vez
    enunciado (phi no unánime ⇒ existe un punto del signo minoritario)".
  - **So** the paper glosses the gap with a lemma that is closed, and offers as its main open target
    a step that only says a non-constant ±1 rule takes both values.
  - **Root fix.**
    - Mechanize the step: the quantitative (iii) already gives sign(b(i*)) = sign(φ̂(∅)) for
      every i*, and non-constancy gives an i* with φ(i*) ≠ sign(φ̂(∅)).
    - Mark Proposition 21 ⊢.
    - Re-check Corollary 6. Its row also lists the ratio identity b(T)/φ(i*) = ρ g_ρ/g as missing.
    - Rewrite N 11's prescription around what is actually open.
- **J2. Three places disagree on what the two Red Queens share.**
  - **The three statements.**
    - The glossary (App. I): "comparten sólo el nombre, no el mecanismo".
    - L.2 / K.24 (l.~6001): "comparten sólo el nombre y la metáfora".
    - K.8 (l.~4565): "comparten sólo el mecanismo (acoplamiento antisimétrico) y la metáfora".
  - **Which one is wrong.** K.8 is false for RR1. RR1 is γ > 1, a real eigenvalue crossing: with
    a = 1 the cross product is bc = γ > 0, so by Proposition 7(iii-bis) a change of units removes
    the antisymmetric part entirely. K.8's own preceding paragraph compares RR2 with the γ < 0
    rotation, not with RR1.
  - **Root fix.** K.8 should say the two share the metaphor, and that RR2 shares its mechanism
    with the γ < 0 rotation of Corollary 1, not with RR1.

### P2

- **Proposition 13's parenthesis** ("si los estacionarios no son aislados … sigue siendo un
  conjunto hecho sólo de puntos fijos") is false in general.
  - **What holds.** In a planar C¹ flow, a regular point of an ω-limit set that contains no
    periodic orbit has α- and ω-limits made of equilibria. So the set is equilibria plus
    connecting orbits.
  - **The conclusion survives.** Definition 6's exclusion list covers exactly that, so "no bounded
    chaos" still holds.
  - **K.14's last remark disagrees.** It says Proposition 13 "declara explícitamente sin cubrir"
    the case, while Proposition 13 claims to cover the conclusion.
- **Stale convention list.** Observation 11bis (l.~5615) calls ε "una hipótesis importada, en la
  misma convención que Baillon–Haddad/Brouwer/Opial". Baillon–Haddad is no longer imported for
  Observation 11 since the fifteenth pass.
- **Mislabel.** K.13 "Retardo" (l.~5485) calls the opposite-sign fast-layer block "la Reina Roja
  rotacional de la Definición 9". Definition 9 is about the slow game's J.
- **Wrong case.** F.6 calls Observation 7's formula, with general V±, "el caso n = 1" of the
  linear-transport formula. Linear transport V = MC forces V₊ + V₋ = 0, so only the centred
  sub-case is.
- **Dimension label.** Definition 11 puts b^P, b^E in ℝ^d and Cl(d,0); behaviour lives in
  ℝ^{d_v} (Definition 1, where d is the comparison dimension). The same label recurs in M.3 and
  Appendix A.

### Recommended order

1. J1: mechanize the step and fix the glosses and N 11.
2. J2.
3. P2.

### Sixteenth-pass fixes (2026-10-13)

- **J1, root fix in Coq.** New file `MinorityNeighbourhoodFails.v`: 12 Qed, 0 Admitted, 0 Axiom,
  0 Hypothesis, only the stdlib's Reals axioms; native `coqc` and WASM `check.sh`.
  - **What it proves.**
    - `prop21iii_minority_neighbourhood_fails`: (iii) in existential form. A rule with different
      ±1 values at two neighbourhoods fails the rounding at one of them, past the quantitative
      threshold.
    - Corollary 6 in general n and for any separating coordinate k:
      - `cor6_terms`: the expansion of φ = s_k·g is g's with bit k set;
      - `mn_fwchi_ins`: the inserted coordinate's character splits off;
      - `cor6_behaviour_ratio`, `cor6_rule_ratio`, `cor6_product_identity`: the ratio identity
        b(T)/φ(i*) = ρ g_ρ/g, written without division;
      - `cor6_separable_rule_fails_general_n`.
  - **Coordinate restriction removed.** The first draft fixed the coordinate at position 0. That
    would have left a "relabelling not mechanized" caveat, so the file was generalized with an
    insertion at position k instead.
  - **Registry and summary files.**
    - `_CoqProject`: the new file follows `FourierWalshGeneralN.v`.
    - `FourierWalshGeneralN.v` header updated.
    - TEST_SUMMARY: new row; updated rows for FourierWalshGeneralN and MeanCannotOpposeEveryValue.
    - Verification table: new row; Proposition 21 and Corollary 6 rows now ⊢.
  - **Paper.**
    - §6.1 item 4 marks Proposition 21 ⊢ and Corollary 6 ⊢.
    - §6.4 rows: Proposition 21 states the existential step and says it is not the
      MeanCannotOppose lemma. The Corollary 6 row now gives general n and any k, with Rule 30
      kept as a separate instance.
    - L.4 (proof gloss, attribution, two remarks) and N 11 (no "hueco declarado"; the (a)
      prescription removed, the USP characterization kept as the open problem).
- **J2.** K.8 now says RR1 and RR2 share only the metaphor. RR2 shares its antisymmetric mechanism
  with the γ < 0 fast rotation, not with RR1 (bc > 0, removable by units). Glossary, Appendix L
  and K.8 now agree.
- **P2.**
  - Proposition 13's parenthesis states the planar fact without finiteness: equilibria plus
    connecting orbits. K.14 now says the case is outside the trichotomy but not the conclusion.
  - Observation 11bis's convention list no longer names Baillon–Haddad.
  - The K.13 delay paragraph says "contraparte en la capa rápida" of Definition 9.
  - F.6 restricts the n = 1 claim to the centred part.
  - Definition 11, M.3, the Observation 15 reading and Appendix A now use ℝ^{d_v} / Cl(d_v,0)
    and d_v = m.
- **Guards.** `tests/test_floor_and_reading_claims.py`, now 13 tests:
  - six paper-banned phrases, each present in the pre-pass text and absent now;
  - a check that the ⊢ claim for Proposition 21 and Corollary 6 has its Coq theorems.
- **Counts and registry.** 214 theories and 47255 lines (paper, CLAUDE.md = AGENTS.md, README).
  `result-ids.json` was regenerated.
- **Loss audit** against the pre-pass paper: 12 sentences gone. All twelve are the retracted
  "combinatorial step is open / Corollary 6 ◐" statements, which are false now.
- **Authoritative run** (`LIBERTAD_REQUIRE_COQ=1 LIBERTAD_REQUIRE_LIFEGPT=1 pytest tests/`): 1000
  passed, 0 failed, 0 skipped, exit 0 (3918 s).

## Seventeenth pass (2026-10-13): contradictions and nonsense, after the sixteenth-pass fixes

Scope:
- **Mechanical cross-checks on the paper.**
  - §6.4 partition: every numbered result appears in exactly one row.
  - §6.1 status marks against §6.4 rows: all 29 agree.
  - Axiom inventory against the files.
  - Per-file `Qed` counts quoted in the paper and in TEST_SUMMARY, against the files.
- **The project documents a reader meets first:** README.md, coq/README.md, NUCLEO.md.

Detector check: the `Qed`-count detector was hand-checked on four of its fifteen TEST_SUMMARY
hits. Two are real staleness; two are artifacts, e.g. the K3 row quoting k = 1's "18 `Qed`".

Nothing has been edited.

### P1

- **K1. The README calls the conditional slow-game theorem "the central result, exact and proved".**
  - **What the paper says instead.**
    - The abstract names the operational definition as what is new.
    - §1 and §6.3 file the slow game as apparatus ("no una tercera libertad").
    - §6.4 marks Theorem 1 ◐.
    - K.1 shows the slow game has no game dynamics on F.
  - **Second error in the same paragraph.** It summarizes Corollary 6 as "las
    separables-por-coordenada-no-balanceadas nunca [sobreviven]". The separable rule φ = s_k·g is
    itself balanced; it is the inner g that is non-balanced.
  - **Root fix.** Rewrite the README's first two paragraphs from the abstract and §1.1.
- **K2. coq/README.md contradicts the tree it documents.**
  - **The tree.** It lists about half the 214 theories (≥ 40 absent, including every file of the
    last four passes).
  - **`Libertad.v`.** Described as "imports everything"; it is a 7-line stub with one `True` lemma,
    and it is counted in the paper's 214.
  - **The tests note.** "All 9 files under `tests/`": there are 10.
  - **"Why no MathComp".** The section says every proof was rebuilt in `Coq.Reals`, while
    `coq/theories_native/` holds 39 MathComp theories the paper cites.
  - **Title.** The document is titled with a former paper name. *(Corrected afterwards: it is the
    repository's current title, used by README.md and CITATION.cff, not a former one. The
    title change made in the seventeenth-pass fixes was reverted.)*
  - **Root fix.**
    - Replace the hand-maintained tree with a pointer to `_CoqProject` and TEST_SUMMARY, which the
      guards keep complete.
    - Describe both blocks.
    - Either make `Libertad.v` import the theories or stop counting it and say it is a stub.
- **K3. NUCLEO.md, the durable-facts index, still carries facts the last two passes retracted.**
  - l.111: "Corolario 6 queda ◐ … el paso combinatorio de 21(iii), que sigue ∅"; both are ⊢ now.
  - l.109: "Luego J = Dḡ = 0 ahí", with no −ln Z / weight-decay scope. l.119 adds that scope two
    entries later, so the two entries disagree.
  - **Root fix.** Amend the entries in place, not by appending: NUCLEO is read as current state.

### P2

- **Paper, §6.4 partition.** Proposition 23(vi) is counted twice. The main Proposition 23 row (⊢)
  covers "de (vi), todo salvo el umbral", and (vi) has its own row (◐). The section says each
  part appears in exactly one row.
- **Paper, §6.4 K.1 row.** It says `SlowRuleGameFrozenAtFastEquilibrium.v` has "17 `Qed`"; the
  file has 19.
- **TEST_SUMMARY.** At least one more real stale count, `CoupledSmallGainGlobalDecay.v`, 6 vs 16.
  The remaining twelve detector hits are unverified.
  - **Root fix.** A guard that compares the last "N `Qed`" of each row with its file, with an
    explicit exemption syntax for rows that quote other files.
- **README.**
  - "una curaduría de 27 de las 200": the theory count is 214.
  - The soft-CA lab is attributed to "Apéndice I", which is the glossary.

### Recommended order

1. K1–K3.
2. The two paper P2 items.
3. The TEST_SUMMARY count guard.

### Seventeenth-pass fixes (2026-10-13)

- **K1, README, and its root cause in the labs.**
  - **The README paragraphs.** The first two paragraphs are rewritten from the abstract and §1.1:
    - the operational definition is what is new;
    - Theorem 1 is a conditional local criterion and apparatus;
    - the open problem is named;
    - Corollary 6 is described correctly (the separable rule's remaining factor is the
      non-balanced one).
  - **Where the wrong appendix came from.** The README's "Apéndice I" was copied from the
    soft-CA lab, which cited "Apéndice I, Proposiciones 5 y 14". The lab builders hard-coded
    result and section numbers from older layouts:
    - "Apéndice J.8/J.9", "I.1–I.3", "I.4" and "§4.5.10" no longer exist;
    - "Proposición 8" stood for the LQ game (now 9);
    - "Observación 7" stood for non-identifiability (now 6);
    - "Lema 2" stood for the probing protocol (now Proposición 10);
    - the Shannon lab put H(w) in §2.1 (it is in Appendix C).
  - **Root fix.** `analysis/paper_refs.py` resolves `[[ref:<uuid>]]` tokens against
    `manuscript/result-ids.json`, which the project already declares as the way tools cite
    results. It is called in `template_base.render_page` and in the two labs that render on
    their own.
    - Every numbered reference in the 11 lab builders is now a token.
    - An unknown id fails the build.
    - New guard `tests/test_lab_paper_refs.py`: no literal result or subsection numbers, every
      token resolves, every § exists. Against the HEAD builders it flags 25 stale references in
      four files.
  - **Lewin lab.**
    - It equated |λ| = R₀ throughout and wrote "|λ| = γ̂". The paper says R₀ is not |λ|; it
      decides on which side of the circle |λ₀| = 1 + η(gλ′ − μ′) falls.
    - It also called itself "el juego lento" and cited K.13, although the instrument is Appendix
      J and §4.6 says it is not the slow rule game.
    - Fixed in its text, readout, plot label and JS naming (`gammaHat` → `r0`).
    - Renamed "Laboratorio de la instancia softmax — la identidad que se transmite" in the lab
      and in `nav_map.py`.
  - **Regeneration.** The lab, portal, paper, table and map pages and `sw.js` were regenerated
    individually. The orchestrator's embed and shared-components steps were skipped; the
    tracked web files are unchanged (checked against a snapshot).
- **K2, coq docs.**
  - **README.** `coq/README.md` is rewritten as a short guide:
    - the two blocks and their checkers;
    - where the guarded sources of truth live (`_CoqProject`, TEST_SUMMARY, the verification
      table, `result-ids.json`);
    - what "0 Admitted" covers (two content Axioms, Hypothesis files, the stdlib's Reals axioms);
    - how to check, natively (Rocq 9.1 + MathComp) and in WASM (jsCoq 0.17.1);
    - the authoritative run;
    - the unmaintained scaffolding, named as such: `tests/` (broken, one `Admitted`),
      `run_tests.sh`, the Dockerfiles and docker-compose (Coq 8.17), `dune`, `lib/`.

    The hand-kept file tree (about half the files) is removed rather than repaired: TEST_SUMMARY
    and `_CoqProject` are the guarded lists.
  - **Other files.**
    - `coq/TUTORIAL.md` (a five-file setup with proofs "to complete") is replaced by a pointer.
    - `coq/dune`'s title and stale comment are fixed.
    - `theories/Libertad.v` is removed: a 7-line placeholder, described as "imports everything"
      and counted as a theory. Its `_CoqProject` and TEST_SUMMARY entries go with it.
  - **Counts.** 213 theories and 47248 lines (paper, CLAUDE.md = AGENTS.md, README).
- **K3, NUCLEO.** Amended in place:
  - l.109: J = 0 is now scoped to −ln Z, with J = μI under weight decay.
  - l.111: Proposition 21 and Corollary 6 are ⊢, with what the real missing step was.
- **Paper P2.**
  - The Proposition 23 main row no longer covers (vi) (it has its own row), and §6.1 item 9 now
    reads "23, ⊢, salvo 23(vi), ◐".
  - The K.1 row's count is corrected: 17 → 19 `Qed`.
- **Proof counts.**
  - **The rows.** Fifteen TEST_SUMMARY rows were corrected to their files' counts, each checked
    by hand: ten totals replaced, and five rows given a total that names the file.
  - **The existing guard.** `tests/test_paper_restated_facts.py` already had a 60-character
    proximity check, and it saw none of these.
  - **New rules.** Two rules were added to that module, not a new file:
    - a TEST_SUMMARY row's last absolute count must equal its file's count;
    - a count on the same line as a file name, with no other file name in between, must equal
      that file's count.
  - **Non-vacuous.** Against the HEAD TEST_SUMMARY the new rules report 16 rows, and the old
    paper's 17.
  - **Correction during the fix.** A first draft added the rules as a separate test file. It
    duplicated the existing guard, and its appended totals tripped that guard (a total sitting
    near another file's name). Both were corrected.
- **Fast suite:** 791 passed.

### PDF build failure after the fifteenth pass (2026-10-13)

- **Symptom.** `./analysis/build_all.sh` failed in Typst with "unknown variable: tx", from the
  formula `\Vert(D_xF)^tx\Vert^2` added to K.6 in the fifteenth pass.
- **Root cause.** Pandoc's Typst writer glues a one-character superscript or subscript to the
  next token (`^t` + `x`, `^t` + `parallel`). The pipeline handled this with a hand-kept list of
  literal replacements, one per past instance. Every new formula of that shape broke the build
  until someone added an entry.
  - Braces in the source do not help: pandoc drops them for one-character scripts. A trial
    bracing of 191 superscripts changed nothing in the output and was reverted, leaving the paper
    byte-identical.
- **Fix.** `analysis/build_pdf_typst.py` gained `split_glued_scripts`.
  - **How it works.** For each identifier glued to `^`/`_` inside math, it asks Typst whether the
    identifier exists (one cached probe per distinct name). An unknown name is split where both
    halves are names Typst knows; a real multi-letter name (`max`, `top`, `times`) is left alone.
    That distinction is what an earlier regex attempt, documented in the file, could not make.
  - **The old list.** Its math entries are removed; the non-math entries (`#horizontalrule`, the
    non-breaking hyphens) stay.
  - **Same output for past cases.** On the current paper the splitter makes exactly the old
    list's eleven splits, plus the three new ones (`tx`, `tbar.v.double`, `topchevron.l`).
- **Result.** The PDF builds (`artifacts/paper.pdf` and its web copy).
- **Test.** `tests/test_build_pdf.py::test_glued_scripts_are_split_and_real_names_kept` checks
  that the past instances split, that `_max` stays, and that text outside math is untouched.
- **Authoritative run for the seventeenth-pass fixes** (`LIBERTAD_REQUIRE_COQ=1
  LIBERTAD_REQUIRE_LIFEGPT=1 pytest tests/`): 1006 passed, 0 failed, 0 skipped, exit 0 (4080 s).
  - The paper briefly carried the reverted brace edit while that run was in progress, and the
    PDF test was added after the run had collected its tests.
  - So the paper-reading, registry, lab-reference and PDF tests were re-run on the final tree
    afterwards; they pass.

## Approachability pass (2026-10-13): project skill `deep-review-pass`, newcomer reading

- **Acronyms (STYLE_GUIDE §XI).**
  - **The problem.** Fifteen acronyms broke the project's own rule that an acronym is spelled out
    at first use:
    - EMA was used in §1.1 but expanded only in §2.2;
    - GAN and RL appeared in §5 before §6.2;
    - MLP, KL, LTF, KKL, QK/OV, LLM, PSD, SVD, IVT and "DE" were never expanded;
    - KM was expanded only in a heading.
  - **The fix.** All fifteen are now spelled out at first use. The loss audit against the
    pre-edit paper shows 0 lost sentences.
  - **The root cause.** §XI was only written down. `tests/test_acronyms_spelled_out.py` now checks
    it: every acronym must be registered with its spelled-out form, and that form must appear
    next to its first use. Against the pre-edit paper it flags all fifteen. STYLE_GUIDE §XI
    records that the rule is now checked by a test.
- **Title.** The seventeenth-pass fixes had retitled coq/README.md and coq/dune after the paper,
  calling the repository title "a former paper name". It is the current title of README.md and
  CITATION.cff, so that change was reverted.
  - Open for the author: the project carries two titles, "Libertad cuantificada y reglas de
    autómatas" (repository, citation) and "Libertad cuantificada en dinámicas acopladas de dos
    jugadores" (paper).
- **Proposed, not applied (structural; needs the author's sign-off).**
  - §1.1's "El estatus de la estabilidad rápida, en corto" is a 629-word paragraph. It uses about
    fifteen technical terms before §2 defines any of them (rama saciada, hoja conservada, Nash
    miope, lazo consulta–valor, log-partición, gauge, aritmética de intervalos).
  - §6.1 item 3 is 671 words, and the "Delta" entry of §6.2 is 509.
  - Detector check: the longest hit, a 1114-word §6.2 block, is a bulleted list that the paragraph
    splitter merged into one block, not a paragraph.
- **Title decided by the author:** "Libertad cuantificada y reglas de autómatas" everywhere, now
  including the paper's front matter (previously "… en dinámicas acopladas de dos jugadores"),
  `coq/run_tests.sh` and the web manifest's description.
