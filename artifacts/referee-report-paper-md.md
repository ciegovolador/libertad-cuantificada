# Referee report — *Libertad cuantificada: definición, formalización y medida de un acoplamiento dinámico de dos jugadores*

**Manuscript:** `manuscript/paper.md` (3305 lines, ~272 KB, Spanish)
**Reviewer stance:** top general-mathematics / mathematical-foundations journal, ruthless rigor.
**Verification performed:** every non-trivial closed-form claim in the spine was re-derived symbolically (sympy) by this reviewer — Prop 3, Prop 8(i)–(vi), Cor 1, Cor 2 (LQ), Prop 9, Prop 11, Prop 13, Prop 16(i,ii,iv,v), Obs 1bis (Price, R=2,3,4), Obs 9. **All pass.** No arithmetic or algebraic error was found in the core. The criticisms below are therefore structural, not computational.

---

## 1. Recommendation

**Reject in current form for a top *mathematics* journal; strong candidate, after major revision and restructuring, for a mathematical-modeling / dynamical-systems / complexity venue (e.g. SIAM Review as an expository article, *Physica D*, *J. Nonlinear Sci.*, or a foundations-of-ML venue).**

The reason is not correctness — the mathematics that is present is correct and, unusually, machine-checked. The reason is **novelty density and object mismatch**: the genuinely new theorem content is thin relative to a 270 KB manuscript, and the flagship theorem's hypotheses are not satisfied (one is *proven false*, Obs 9) by the flagship object it is motivated to describe (softmax attention). A top math journal evaluates the delta over existing theorems; here the delta is a *construction and framing*, not a theorem. That is a real and interesting contribution, but it is a modeling/foundations contribution and should be submitted as one.

The single most important revision is to **make the paper's own honest self-assessment structural rather than confessional**: the caveats currently living in §4.5.10, Obs 9, and the §6.1 epistemic warning are exactly the points a referee seizes on, and they belong in the abstract and introduction.

---

## 2. Major points

### M1. The central theorem is an application of known results; the delta must be stated exactly.

Teorema 1 (local exponential stability of the slow ODE $\dot\theta=-\bar g$ when the game Jacobian $J$ is positive-stable) is proved (G.9) by the standard converse-Lyapunov construction $P=\int_0^\infty e^{M^\top t}e^{Mt}\,dt$ for the Hurwitz matrix $M=-J$, with part (ii) *imported verbatim* from Khalil (2002, ch. 4). This is textbook first-Lyapunov-method material. Its game-theoretic content — that local convergence of gradient-type learning to a differential Nash equilibrium is governed by the spectrum of the game Jacobian — is **already the main theory of Ratliff, Burden & Sastry (2016) and Mazumdar, Ratliff & Sastry (2020)**, both of which the paper cites. Composing that with Borkar's two-timescale reduction (Hecho 5) to pass from the coupled iteration to the slow ODE is, again, an application of an imported theorem.

A top journal will ask: *what is the theorem here that is not in Ratliff–Sastry + Borkar?* As written, the honest answer appears to be "none at the theorem level; the novelty is the construction that instantiates them." That is defensible — but it must be **stated in one explicit paragraph** ("Relation to Ratliff et al. and Borkar"), pinning down precisely which hypotheses, which conclusion, and which object differ. If, after writing that paragraph, nothing differs, then Teorema 1 should be demoted from "central result" to "Proposition (specialization of [Ratliff et al. 2020] to the field of Def. 1)," and the paper's genuine contribution relocated to Prop 8 and the construction.

### M2. The flagship conditional is vacuous — indeed false — on the flagship instance.

Teorema 1 is conditional on (H1)–(H4). The object the paper is *built to describe* is softmax attention. Yet:

- §4.5.10's own table marks (H1) Open, (H2) Partial, **(H3) failing**, (H4) Open for softmax; and
- **Obs 9 (G.17) proves (H1) is false**, not merely unproven, in the *only* closed-form softmax instance: for $C_\pm=\pm1$, $V_+=1,V_-=-1$, the fixed point has $F'(0)=1+\eta/T>1$ for all $\eta,T>0$ — a repeller. (Verified by this reviewer.)

So the theorem's hypotheses fail on the canonical example. The paper's rescue (§4.5.7) is to **switch models** to linear attention ($\phi(x)=\exp(x/\sqrt d)$) plus quadratic free energy, for which (H1)–(H4) become theorems (Routh–Hurwitz 2×2, in Coq). This is legitimate, but it means **the theory as proved applies to a modified model, not to the transformer/softmax object used to motivate it.** A ruthless referee requires this gap — "the object we can prove things about is not the object we introduced" — to be the first thing the reader learns, in the abstract. Currently a reader can reach §4.5 believing the theory covers attention.

**Proposed fix:** restate the abstract and §1 around the linear-attention model as the *primary* object with the closed-form theory, and present softmax as the motivating-but-open case with Obs 9 as an explicit negative result. This is more honest *and* stronger rhetorically: "we exhibit a natural attention-like model where the two-freedoms theory is fully closed (Coq-verified), and we prove the softmax instance falls outside it" is a cleaner claim than the current implicit "the theory is about attention."

### M3. The analyzed object (slow ODE) is not the object that runs (discrete constant-step iteration).

Two compounding idealizations sit between the theorem and any implementable system, and both are currently under-quantified:

1. **Timescale reduction (Hecho 5, Borkar).** Borkar's two-timescale SA theorem requires the Robbins–Monro step conditions ($\sum\eta=\infty$, $\sum\eta^2<\infty$, ratio $\to0$). §4.5.10 concedes the paper uses **constant steps** — (H3) fails — so the reduction $\theta_k\rightsquigarrow\dot\theta=-\bar g$ is not licensed by the cited theorem. §4.5.11 offers only an $O(\eta+\eta_s/\eta)$ tracking bound.
2. **Continuous-flow analysis of a discrete map.** Teorema 1 analyzes the ODE; the system is a discrete iteration.

For a top journal, the chain *discrete coupled iteration → slow ODE → local stability* must be a **theorem with explicit constants**, not a sequence of "under (H*) it tracks." Either (a) prove a constant-step tracking theorem that quantifies the gap to the ODE's basin (the $O(\eta+\eta_s/\eta)$ claim needs a proof, not a citation), or (b) restrict the whole development to the decreasing-step regime and say so up front. As it stands, M2 and M3 together mean the flagship theorem describes an idealized flow that neither the softmax model (M2) nor the implemented constant-step dynamics (M3) actually realize.

### M4. The appendices are a research program, not results, and they dominate the manuscript.

Appendices H (14 sub-items), M, and L.3 consist almost entirely of "identificaciones señaladas, no desarrolladas" — DPO, RSI, $R_0$ epidemiology, Cournot/Theocharis, Lotka–Volterra, Levenshtein edit metrics, the Johari window, Kalman controllability, empowerment, complejidad económica. Each ends with an explicit "falta para ser resultado." A top mathematics journal does not publish a catalog of undeveloped analogies, however erudite; it reads as pattern-matching whose falsifiability is deferred indefinitely, and it **quadruples the length while adding zero proved theorems.**

- **Cut** App H and App M entirely (or spin them into a separate "connections and conjectures" note). Nothing in §2–§6 depends on them (the paper says so itself, line 2106).
- **App L (Clifford/bivector):** the one durable output is Prop 13's gyroscopic criterion $\det J=\det S_J+\|B_A\|^2$ (m=2) and its decision tree (Cor 4). But this is **elementary 2×2 linear algebra** — I verified it in three lines without any geometric algebra. The Clifford apparatus (Def 10, Lema 3 iso, Prop 12, Prop 16) is not doing work a referee finds necessary; it is expository dressing on $J=S_J+A$ and Bendixson (1902). Strip App L to a two-page linear-algebra section stating Prop 13/Cor 4 directly, and move the multivector language to a remark. If the Clifford structure is meant to be load-bearing, the paper must exhibit a result that *cannot* be obtained without it — currently there is none.

### M5. The identification "freedom = spectral edge" is a strong claim presented as a definition.

Definitions 4 and 5 *define* libertad-de-meta as $1-\gamma$ and libertad-de-continuación as the condition $|\lambda|=1$. §6.2 cites the axiomatic freedom-measurement literature (Pattanaik–Xu 1990, Sen 1985/1992, Carter 1999, Sugden 1993, van Hees 1998) but does **not** argue that this dynamic coupling measure captures, refines, or is even commensurable with those treatments. Equating "freedom" with "marginal dynamical stability / the edge of chaos" is a substantive philosophical position, not a neutral naming choice, and a referee (and every social-scientist reader) will demand either:

- an explicit argument that the spectral-edge measure recovers desiderata from the axiomatic literature (e.g. monotonicity under option-set inclusion, the Pattanaik–Xu axioms), **or**
- an explicit disclaimer that "libertad" is a technical term of art, chosen for suggestiveness, not intended to formalize the ordinary or philosophical concept.

Without one of these, the paper's title claim ("definición ... de un acoplamiento ... [de] libertad") is unearned. Given the author's stated background (computational social science), the first option is the higher-value one and would materially strengthen the foundations claim.

### M6. Length and language.

270 KB in Spanish. The proved mathematical content (Def 1–9, Lema 1–2, Teorema 1, Prop 2–8, the G.1–G.17 proofs, Prop 5) is ~30–40 pages. The remaining ~70% is exposition, three-way readings (App C), taxonomy (App E), worked illustration (App F), and the undeveloped-analogy appendices (M4). **Split the manuscript:** (a) a tight ≤30-page mathematics paper — the slow rule-game local stability theory + the LQ closed form + Obs 9 negative result + Coq — in **English**; (b) a separate foundations/position essay carrying the framework, the three readings, the taxonomy, and the connections. Top math journals are English-only, and the current length would draw a desk-length objection before the mathematics is reached.

---

## 3. Specific technical points

### T1. Proposition 2 is oversold as an estimator (§3, G.3).

Prop 2 shows $\mathbb E[\hat\gamma]=\gamma(\xi)$ for **some** $\xi\in(v_1,v_2)$ by the mean value theorem. This is a *mean-value existence* statement, **not** an unbiased estimator of $\gamma$ at a specified point: the bias is $\gamma(\xi)-\gamma(v_0)$ and depends on the (unknown) curvature $u''$ over the interval. The paper's slogan "la libertad se mide" leans on this, but a top journal wants the actual estimation theory: (i) with observation noise, what are the estimator's **variance and consistency**? (ii) the interval width trades bias against variance — is there an optimal $\Delta v$? (iii) the Wald sequential test is cited (§3) but only covers *simple* hypotheses, whereas estimating a continuous $\gamma$ is a composite/point-estimation problem. As stated, Prop 2 is a correct but modest first-order remark; either develop the statistics or downgrade the rhetoric. Same comment applies to Prop 17 (G.14) one level up.

### T2. Appendix K is an orphan.

App K lays out Kuznetsov's first-Lyapunov-coefficient procedure to decide super/subcritical Hopf at $\min\Re\lambda=0$, but **no $l_1$ is ever computed.** The reason is structural and worth stating plainly: in the LQ case (Prop 8) the reduced dynamics are *exactly linear* ($\bar g=J\theta$, no cubic terms), so the threshold $c_0-a_0=2$ is a **degenerate linear center** (Prop 8(iv): exact closed orbits), not a Hopf bifurcation with a computable $l_1$; and in the softmax case the model is not closed-form, so $l_1$ cannot be evaluated either. Hence §5's "Hopf coefficient open." That is honest, but it leaves App K computing nothing. Two options: **(a) cut App K to a one-paragraph remark** noting the open coefficient; or **(b)** — higher value — construct the *smallest nonlinear* extension of Prop 8 (e.g. cubic correction to the reduced free energy, or the leading softmax nonlinearity) where $l_1$ *is* computable, and actually evaluate it. Option (b) would convert an open problem into a genuine new theorem — this is the clearest place in the paper to add real content.

### T3. The "exact cycle" at threshold is structurally unstable — say what it does and does not tell us.

Prop 8(iv)/(v) and H.7 correctly note the $c_0-a_0=2$ center is Hamiltonian-type and destroyed by any $S_J\neq0$ (Lotka–Volterra fragility). Good. But then the headline "exact closed orbits at threshold" is a **non-generic, measure-zero** phenomenon that says little about the softmax system's behavior *near* its edge — where the nonlinear terms (absent in LQ) decide everything (see T2). The paper should state explicitly that the LQ trichotomy is exact but that the *interesting* edge behavior (which the transformer would actually exhibit) is precisely the part the LQ model cannot see.

### T4. Two-region (H1) criterion — generalize or scope it (Obs 9 / G.17).

Obs 9 gives the exact (H1) criterion only for $N=2$ regions, scalar keys $C_\pm=\pm1$. This is the sole rigorous statement about softmax (H1), and it is a negative one. For the theory to bear on real attention the paper needs at minimum the $N\ge3$ or vector-key criterion, or a clear theorem that (H1) generically fails for residual-connection softmax (which Obs 9 suggests). A conjecture-with-evidence would be acceptable if labeled; silence past $N=2$ is not, given how much weight Obs 9 carries.

### T5. Figure 2 empirical claims need a stated protocol (App F.3).

Fig 2 asserts signs of the maximal Lyapunov exponent for elementary CAs (rule 30 $\Lambda>0$, rule 110 $\Lambda\approx0$). Estimating $\Lambda$ for a *discrete* CA is method-dependent (defect/damage-spreading velocity, not a Jacobian), and the paper's own convention requires every figure regenerable from `analysis/`+`data/`. The referee needs: the exact estimator, seed, lattice size, and transient — and each `≈` cell in the App E tables needs a citation to the *specific exemplar*, not to the phenomenon. Otherwise these are unfalsifiable as printed.

### T6. Borkar step-size condition (repeat of M3, as a checklist item).

State explicitly, at the point Hecho 5 is invoked, that the decreasing-step conditions are what license the ODE reduction, and that the paper's constant-step implementation therefore relies on the (still-unproved) tracking bound of §4.5.11, not on Hecho 5 directly. Right now Hecho 5 reads as if it applies to the implemented system.

---

## 4. Minor points

- **Notation collisions** are handled with unusual care (App I, J, and the inline "aviso de homónimo" notes). This is a genuine strength; keep it.
- **Coq formalization (30 theories, ~5100 lines, 0 `Admitted`)** is a real asset rare in this literature and should be foregrounded, not buried in §6.4 — but the coverage table must stay honest: Teorema 1 is verified only for the 2×2 Routh–Hurwitz case (`Stage4.v`), and that limitation belongs next to the theorem statement, not only in §6.4.
- **§6.1's ranked contributions with epistemic warning** ("outside item 1 there are no deep new theorems") is admirable and should be *promoted* to the introduction, not left to §6.
- **Price identity (Obs 1bis)** and the fluctuation–dissipation reading (App C) are correct and pleasant, but they are re-expressions of standard identities (softmax Jacobian = Fisher information = covariance under $w$); label them as expository bridges, which the paper mostly does.
- **Reference hygiene:** 121 entries with real DOIs/arXiv IDs — good. But several load-bearing "recent" citations (Weco 2026, Odrzywołek 2026, Chen 2026, Gurnee et al. 2026, Chalmers-adjacent RSI cluster) are preprints or non-peer-reviewed; where an argument leans on them (H.12 Weco, C footnote Odrzywołek), the paper should either not lean or flag the citation's status inline (the Odrzywołek footnote already does this well; H.12's Weco does not).

---

## 5. What is genuinely strong (calibration)

A ruthless review is not a hostile one. The following are real:

1. **Internal correctness.** Every closed-form claim I checked is right. That is rare.
2. **Self-honesty as method.** Declared-conditional theorem, declared-false (H1), epistemic marks (⊢/◐/∅/~/≈/—), ranked contributions. This is how mathematics should be written.
3. **The LQ closed form (Prop 8).** The trichotomy $c_0-a_0\lessgtr2$ (converge / exact cycle / escape), with the game Jacobian, its $S_J/A$ split, and $\omega=\sqrt{2/D}$, is a clean, verifiable, self-contained result. **This — not Teorema 1 — is the paper's best mathematical object.** Consider building the paper around it.
4. **Machine-checked proofs** at a scale essentially unseen in mathematical-social-science.

---

## 6. Concrete revision plan (in priority order)

1. **Reframe abstract + §1** around the object mismatch (M2): linear-attention model = the closed theory; softmax = motivating-but-open, with Obs 9 as an explicit negative result. Promote §6.1's epistemic ranking here.
2. **Add a "Relation to Ratliff et al. (2020) and Borkar (2008)" paragraph** stating the exact theorem-level delta of Teorema 1 (M1). Demote Teorema 1 if the delta is null; elevate Prop 8.
3. **Prove the discrete→ODE constant-step tracking bound** with explicit constants, or restrict to decreasing steps (M3/T6).
4. **Cut App H and App M**; strip App L to the 2×2 linear algebra behind Prop 13/Cor 4 (M4).
5. **Either compute a first Lyapunov coefficient** in a minimal nonlinear extension of Prop 8 (T2/T3 — the highest-value new theorem available) **or** cut App K to a remark.
6. **Develop or downgrade Prop 2/17** as estimators (variance, consistency, optimal $\Delta v$) (T1).
7. **Settle the freedom-definition status** (M5): recover axiomatic desiderata, or disclaim the ordinary concept.
8. **Split and translate** (M6): a ≤30-page English math paper + a separate foundations essay.
9. **Publish figure/measurement protocols** and per-cell exemplar citations (T5).

---

*Prepared after a complete reading of all 3305 lines and independent symbolic verification of the manuscript's closed-form results. No claim in this report about the paper's mathematics rests on a value recalled rather than checked.*
