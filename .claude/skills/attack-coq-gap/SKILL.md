---
name: attack-coq-gap
description: Close a real, well-scoped Coq gap — use when the user says some variant of "work in sources, use native Coq, solve the main issue, make bold thing that moves the whole project forward, follow the process" (13+ occurrences in this project's history), "u need something that moves the needle, do the important thing, follow the plan, be bold," or a terse direct nudge once a target is already agreed ("do it," "what's missing for a fully vectorized theory"). This is a directive to actually prove something, not to plan or survey — pair with `calibration-check` first only if the target isn't already chosen.
---

# Attack a Coq gap

0. **This skill is the default response when a review finds the paper saying more than the
   proof** — not rewording the sentence down. 2026-10-16: Proposición 22(iii) said «no expande»
   with only a nonnegative form in Coq; the reword was rejected («mechanize instead of change
   references»), and the missing step was one file. Reusable pattern from it: *a self-adjoint
   linear map whose form is bounded by ±|x|² does not expand* — by polarization with u = Mv
   (4|u|² = 4⟨v,Mu⟩ ≤ |v+u|²+|v−u|²), no spectral theorem; and *a step bound read off the data*
   via the existing `cauchy_schwarz` of `BendixsonGeneralDim.v`.
1. **Read the target's own source doc and paper section before writing any Coq.** The
   `sources/*.md` file for the gap (or the nearest `coq-verification-table.md` row) usually
   already states the honest scope and the specific remaining piece — don't re-derive from
   scratch what's already been scoped. If no doc exists yet for the thing you're attacking,
   this is exactly `source-integration`'s step 0: write one, even a short one, before or
   alongside the Coq work.
1a. **Read the whole target `.v` file, not just its scope header, before writing a lemma
   into its subject area.** This project came within one `check.sh` run of re-deriving
   `tanh_scaled_lipschitz` and `bsep_lipschitz` from scratch — both already sitting at the
   bottom of `CoupledSmallGain.v`, below the `End Section`, in a witness block the scope
   header never mentions. What caught it was `[Error] <name> already exists`, which only
   fires if the name collides exactly; a differently-named duplicate would have shipped.
   Cheap check before writing: `grep -nE "^(Definition|Theorem|Lemma)" <file>.v` on every
   file you are about to build on, and on the obvious neighbours.
1b. **A "declared gap" is sometimes half-closed already — say which half you closed.**
   `CoupledSmallGain.v` declared the small-gain region's non-vacuity open;
   `ValueChannelCriterion.v` had since *characterized* when it is non-empty, leaving only
   the *witness* missing. Claiming the whole gap would have been an overclaim of exactly
   the kind STYLE_GUIDE §XVII names. Check the neighbouring rows in
   `sources/coq-verification-table.md` for what has already landed against the same gap.
2. **Derive the mathematical content BY HAND first, and verify it before touching Coq.**
   This project's own history: closures that skipped this step and went straight to Coq
   wasted the most time; the ones that worked (deriving Observación 11's descent lemma
   connection, verifying Observación 15's wedge formula algebraically) checked the algebra
   by hand, confirmed it matched the paper's own claim, *then* mechanized. If the hand
   derivation doesn't check out, stop — don't mechanize a wrong claim.
2a. **Trace every hypothesis back to Definitions 1–2 before copying it into a `Section`.**
   The paper's hypotheses are on derived objects (C_i = W_k e_i, V_i = W_v e_i, Z(C), N =
   W_q p). Rewrite each one in those primitives and ask what the hypothesis actually does in
   the proof. Case (2026-10-24, Observación 8): the paper asked for centered keys AND a
   centered perturbation. But at p = 0 the need N is 0, every valence is 0, and the partition
   Z(C) = R does not see the keys. So b(0) is the mean of the virtues, and the one condition
   needed is ΣV_i = 0, which is W_v Σe_i = 0 in Definition 1. The key-centering hypothesis was
   superfluous. The first closure copied both hypotheses and missed it; the user caught it
   («check the definition of C in VN/C, everything is derived from there»). **Mechanical
   check after the proof closes**: for each `Hypothesis H`, grep its use sites. If H is only
   used together with another hypothesis (here `centered_C` appeared only in
   `rewrite …, centered_C, centered_D` to kill Σ(C+D)), the real hypothesis is that
   combination. Replace both with it, and derive the old pair as a corollary lemma.
2b. **A closure that ships with "not built" or "decide whether" items is a caveat, not a
   fix (STYLE_GUIDE §X).** The same first closure reported the paper's own witness (the
   regular simplex) as "not built" and the stale «sin segundo radio» prose as "your call".
   Both took one more hour. Before reporting, re-read every scope sentence you wrote. Each
   "not done" is either done now, or comes with the specific reason it can't be (§3 below).
2c. **"There EXISTS a configuration with an unstable equilibrium" — choose it so the
   eigenvector is exact.** Proposición 24(iii)'s prose took keys ±a·u, ±ε·e_j and let ε→0 to make
   an eigenvalue tend to uᵀW_qv·u: unmechanizable in Coq.Reals (needs spectral continuity). You pick
   the configuration, so pick it to make the linear algebra exact. With a = W_qv·u, keys ±u and
   ±(e_j − (a_j/|a|²)a) give Σ_C·a ∝ u, so W_qv·Σ_C·a = (μ/(d+1))·a. The eigenvector is explicit,
   and there's no limit and no spectral theorem (`ExpansiveLoopConverse.v`, 2026-10-24). Before
   accepting "needs a spectral library", ask whether the free choice in the statement can make an
   eigenvector explicit.
2d. **A rate claim ("collapses at the rate X") gets an EXACT formula first, when the
   construction allows it.** Observación 12 said H(w) collapses «a la tasa e^{-g/T}». Read from
   Definition 2, −ln w_i = ln Z − α_i/T gives H = ln Z − ⟨α⟩_w/T for any valences, and with one-hot
   keys everything is explicit: H = ln(1+(m−1)e^{−1/T}) + ε/T. So H/ε ~ 1/T, and the claim was
   off by a factor 1/T (numerics: H/ε = 11.00 at T = 0.1). An upper bound alone would have
   "confirmed" the wrong rate. The exact identity also removed the dependency on a ∅ result
   (Proposición 16) that had kept the row at ◐ (2026-10-25).
2e. **Test every qualifier against the instance the paper uses, and treat a ∅ row's reason as a
   hypothesis.** 2026-10-25, Proposición 16(i): «para toda regla con virtudes $V_i$ distintas».
   The virtues are φ's outputs in the alphabet, so a binary CA with 8 neighbourhoods has none
   that are pairwise distinct, and the qualifier made the statement vacuous where it was meant to
   apply. Its «sólo si» was true over ALL rules, via a binary witness that misses by ≥ 1/2 at every
   T with no limit needed, and false for a fixed rule. So for an iff, write down what each side
   quantifies over before stating it in Coq. The same statement's T* = g/ln L silently needed
   ln L > 0, which can be derived (δ_A ≤ 2V_max once two virtues differ), so derive it rather than
   assume it. The row's reason for ∅, «laguna de análisis real con exponenciales y series», was
   false: the limit fell to e^x > 1+x, which gives an explicit T₀, and the series to a closed form
   plus the stdlib's `growing_cv`. Before accepting "needs a library", write the single inequality
   the proof uses.
2f. **«X is ⊢ as a case of Y» is a theorem to write, not a sentence; a load-bearing caveat is a
   lemma, not a comment.** 2026-10-25: after closing Proposición 16, I wrote that Proposición 1's
   per-cell content «es ⊢ como caso one-hot de la Proposición 16(i)», and no file instantiated
   it. The fixed-rule caveat («para una regla fija el sólo si no vale») lived only in the .v header.
   An independent check caught both, and each took about ten lines (`proposicion1_per_cell`,
   `proposicion16_fixed_rule_only_if_fails`). Before reporting, grep every Coq name and every
   «caso de»/«se sigue de» you wrote in the paper or the tables. Each must resolve to a `Theorem`
   in a file, and each scope caveat that carries weight must be a lemma (CLAUDE.md: put the
   counterexample IN the file).
2g. **A ∅ that blames a missing object or measure: build the object out of finite pieces, and
   ask which law the quantity actually depends on.** 2026-10-25: Proposición 1 was ∅ because
   «`Coq.Reals` no tiene alfabetos finitos ni autómatas». An automaton is a configuration type, a
   cell type, a local rule and the numbering of neighbourhoods the statement already uses
   (`proposicion1_bridge`; Life on ℤ² decodes 512 neighbourhoods by `destruct` + `reflexivity`).
   Proposición 18 was ◐ because «pide una medida sobre trayectorias». But the hard orbit X_k is
   deterministic, so E[ρ(X_k,Y_k)] sees only the law of Y_k. On a finite board that law is a
   finite sum over boards, and Fubini over boards is an induction on the number of cells
   (`cab_bsum_swap`). Before accepting «needs measure theory», write the expectation out and
   check whether a marginal suffices.
   Same day, Proposición 13: «necesita Poincaré–Bendixson» was true for the general $C^1$ statement
   but not for the instance the statement names and the paper uses (Proposición 9's slow field is
   linear). For a planar linear field one quadratic form, $W=\det A|\theta|^2+|A\theta|^2$ with
   $\dot W=2\,\mathrm{tr}A|A\theta|^2$ by Cayley–Hamilton, settles all three regimes. When a row
   cites a big classical theorem, read which instance the paper actually uses before keeping the ∅.
2h. **A ∅ whose reason is a status is not an obstacle.** 2026-10-25: «no intentado», «nunca
   construido», «ningún archivo construye el estimador», «clasificación usada como hipótesis, no
   proposición separada». None of these names a missing theorem or library. Eight rows went from ∅
   in one pass: Observación 13 is finite information theory on the image of the softmax weights,
   Proposición 10 is a mean-value quotient under the Lema 2 the statement already assumes, and
   Observación 6 is linear algebra once the linearized equation is given. **A Definition row is ⊢
   when a Coq `Definition` states it and a proof uses it** (Definición 10 is the precedent), so
   «it is a definition» is never itself the reason for ∅. And read the neighbours before writing
   (step 1a): `ScaleRayNoMyopicNash.v` already proved that the model's own −ln Z game has
   stationary points that are not myopic Nash, the strongest witness for Proposición 6(ii).
2i. **Before calling a step «not mechanized», grep the theory names, not the row text.** 2026-10-25:
   Apéndice K.3 said «diferenciar la *softmax* sigue sin mecanizar» while
   `fluctuation_dissipation_general_direction` had proved that derivative for two months, and
   Proposición 9's row said «Sigue ∅ la clasificación de trayectorias» an hour after
   `PlanarLinearNoBoundedChaos.v` proved it. A new file can close a gap that another row names, so
   after each closure grep Apéndice O and the verification table for the claim it settles
   (`grep -n 'trayectorias\|por inspección\|sin mecanizar' …`), and update those rows too.
2j. **A limit step «that needs compactness»: look first for a quantitative inequality on the set
   the orbit cannot leave.** 2026-10-25, Proposición 24(i): «presupuesto finito ⇒ g→0 ⇒ p→p*» was
   ∅ because it «needs compactness». But the orbit stays in the sublevel set {φ ≤ φ(p₀)}, which
   admissibility makes bounded (a ball of radius ρ inside conv{C_i} gives ⟨u,C_i⟩ ≥ ρ‖u‖ for some
   i). On a bounded set the qualitative inequality behind uniqueness, x(e^x−1) ≥ 0, has a
   quantitative form, x(e^x−1) ≥ e^{−L}x². That gives strong monotonicity, φ−φ* ≤ ‖g‖²/ν, and a
   geometric contraction of the gap: no completeness, no limit theorem, and a rate on top
   (`FreeEnergyRecursionConverges.v`). Two traps hit on the way. A hypothesis copied under
   `set` stays unfolded until you `change` it to the folded form, or `lra` sees two atoms.
   And `Rsqr_le_abs_1`/`Rabs_def2b` don't fit this bundle, so prove |x| ≤ L from x² ≤ L² by a
   sign split. And `_CoqProject` lines read `-theories/X.v` (leading dash): copy a neighbour's
   line, never type the entry; `test_every_theory_is_registered_in_coqproject` caught it.
   **Same day, the continuous-time halves («need LaSalle»): neither needed it.** Take the solution
   as a hypothesis (derivable, with dq/dt = field), get d/dt φ(q(t)) from the chain rule over
   ln, exp and a finite sum (`rf_dphi`), and turn «derivative ≤ −c·value» into decay with
   h = value·e^{ct} and `MVT_cor1` (`rf_nonincr`). For a coupled pair, prove the region FIRST
   from a fact that holds everywhere (here the global monotonicity of the attention field gives
   V̇ ≤ −κ‖g‖² with no region), then add a distance term for the component V doesn't control
   (W = V + k‖p'−p*‖², with Ḋ ≤ −βD + β‖p−p*‖²) instead of a first-exit-time argument.
   **And check each clause of the statement against a theorem, not against a nearby one.**
   (ii) said «ninguna órbita que arranque fuera de p* se le acerca» while the file proved only
   «φ no baja». The missing step was a smoothness bound near p* (`proposicion24_ii_no_approach`).
2k. **A ∅ that blames «normas de operador»: mathcomp has Schur, and a rescaled norm does the
   rest.** 2026-10-26, Proposición 4 (`Proposicion4SpectralRadiusCriterion.v`, native): `Schur`
   (algebra/spectral.v) gives a unitary P with P D P⁻¹ triangular and the eigenvalues on its
   diagonal. Conjugating by diag(ε^i) shrinks the off-diagonal part to ≤ ε, so a row-sum l1 norm
   bounds the powers. There is no Gelfand formula and no Jordan form. Because ℂ is not totally
   ordered, take the uniform margin as a product ∏(1−|T_ii|), not a max. Traps:
   - **`set t := Num.bound …` followed by `lra`/`nra` used >11 GB and was killed.** The
     reification sees through the let-body. Run `clearbody t` (and every other `set` name)
     before an arithmetic tactic. The system's «low memory» kill looked like an environment
     problem; it was this one sentence. Measure with `/usr/bin/time -f %M` under `ulimit -v`.
     The fixed file peaks at 1.8 GB.
   - **A scratch file that «compiled with 0 admits» earlier is unverified after any edit.** The
     scratch file's Columns section had never compiled: the 261 s run was an older version, and
     four broken proofs sat behind the OOM. Recompile the exact file you port.
   - `coqc -time` prints a `Chars` line for the FAILING sentence too, so its last line is the
     failure, not the last success.
   - `Re` resolves to `Num.Re`, so write `@complex.Re R`. `1%:C` is not syntactically `1`; close it
     with `exact` by conversion. `exprn_egt1` takes `1 < x`, not `1 <= x`. Use
     `field`/`lra`/`ring` with `From mathcomp Require Import lra ring` after `Reals`.
2l. **A ∅ that blames «the implicit function theorem»: read the hypothesis first.** 2026-10-26,
   Lema 2 (`Lema2EquilibriumSensitivity.v`, native, mathcomp-analysis). Its hypothesis, local
   fast stability (K.4), is DEFINED as a C¹ branch of fixed points with ρ < 1. The implicit
   function theorem is the road from the global version to the local one, which the Lema never
   takes. What was left was the chain rule (`diff_comp`, `diff_pair`, `near_eq_derive` for «only
   on U») and one inversion (ρ < 1 ⇒ 1 is not an eigenvalue). Same pattern as 2e/2h: the
   reason given for the ∅ was about a different statement. mathcomp-analysis traps, each of
   which cost a 300 s hang with no error:
   - **`rewrite` near `'d`/`jacobian` terms hangs.** When the pattern fails against another
     `'d`, the unifier unfolds `diff` (defined by choice) and never returns. Build the equality
     as a term instead (`etrans`, `congr1 (fun f => f h)`, `esym`), so every junction compares
     identical terms. A `pose`d local definition is transparent too: `clearbody` it before any
     rewrite (the same trap as `set t := Num.bound` in 2k).
   - **Two structure paths for one ring hang unification.** `u *m jacobian f x` elaborates its
     ring through `Num.NumField`, while a matrix declared `'M[R]_(a,b)` goes through `Real`. Print
     the term with `Set Printing All` and ascribe `(… : 'M[R]_(a, b))` in the helper lemma.
   - Missing pieces, each a few lines: `mx_continuous_entries` (from `filter_forall`), u ↦ uA
     continuous, jacobian(u ↦ uA) = A, differentiable `fst`/`snd` (`HB.pack` a fresh `pose d`;
     write `(U * V)%type` inside `{linear …}` or `*` parses as ring multiplication).
     `Arguments … {R n m}` after every section whose definitions you reuse.
   - **The same day, three more rows fell to the same reading.** Observación 6 «needs the
     implicit function theorem»: a uniform contraction gives the branch directly. Existence
     needs no completeness (the minimum of ν(gx−x) over a compact invariant ν-ball is 0).
     Differentiability needs ‖Δ‖ ≤ M‖h‖ plus the first-order expansion of F. Invertibility of
     I − D_xF comes from ν(D_xF y) ≤ c ν(y). Proposición 6 «needs multivariate Taylor»: one-
     variable MVT twice along the segment, plus the compactness of the sphere for a uniform λ.
     Definición 9 «needs the spectrum of an m×m matrix»: the native block has it. More traps:
     a pair's norm needs `From mathcomp Require Import prodnormedzmodule`; `nearW` and
     `cvgrPdist_le` cannot infer the Filter on matrix neighbourhoods (use `nbhs_ballP` with a
     radius); interval sets need `interval set_interval` imported and are written
     `[set` `[a, b]%R]`; `x*(theta*)` in a header closes the comment (rename to `xstar`).
     And a contraction stated in «the» norm is weaker than the paper's «uniform contraction».
     State it in an arbitrary ν with equivalence constants, and prove the max norm is an
     instance (`maxnorm_is_nu`).
   - **Reading the paragraph, not just the row, found the next gap.** The reduced-law row said
     «∅ todo fuera de la instancia escalar», and the body claims three general facts: Ḃ = −2μB
     for matrices, decay along every solution, and autonomy of u = W_qᵀW_k on the balanced
     slice. Autonomy is uniqueness of the psd square root ((W_qᵀW_q)² = uuᵀ). Proof: take an
     eigenvector v of P − Q; vᵀ(P² − Q²)v = λ(vᵀPv + vᵀQv), and a psd form vanishing at v kills
     v. Traps when `Rstruct`'s R meets Coq's real lemmas:
     - `exp`'s argument is parsed in `R_scope` (`Rmult`), the rest in `ring_scope` (`GRing.mul`).
     - `%R` is the delimiter of BOTH scopes, so `(a * b)%R` is still ring multiplication.
       Write `Rmult a b`.
     - A numeral `0` can be `IZR Z0` in one place and `Algebra.zero` in another, and rewrites
       won't match across them.
     - Convert with `have Hconv : forall x y : R, x * y = Rmult x y := fun x y => erefl`, then
       `apply: lemma; exact: H`, which succeeds where `exact: (lemma H)` fails on the sort.
     - mathcomp's `field` wants `x != 0` facts in the context beforehand.
     - Generalize matrix products (`move: (A *m B) => X`) before an entrywise `ring`.
2m. **When Coq's hypothesis is a cruder bound than the paper's wording, state the paper's
   hypothesis and prove the crude one as an instance.** 2026-10-30, Observación 19: the paper's (i)
   says «the contribution of Δ to the symmetric part stays inside the margin», and the file took
   `o19_DC c < r0`, an entrywise constant valid for every weight, which is a sufficient condition
   and not the statement. An independent check caught it after the row was marked ⊢. The fix was
   to take `D` with `Hcov : Cov_w(Δ·v, a·v)/T ≤ D‖v‖²` on the ball and `D < r0` as the Section
   hypotheses, and to keep the old constant as a lemma (`o19_cov_explicit`). Same reading for a
   «Sea X el margen…» in a statement: X is a defined quantity, so derive it. `Hmargin` became
   `o19_margin_derived`, with r0 an explicit formula from admissibility plus a lower bound on the
   softmax weights over the ball. **Check after every closure**: for each Section `Hypothesis`,
   find the clause of the paper statement it encodes, word for word. If none matches, it is
   either an extra assumption or a stronger form of one.
   **Composing two chains in WASM**: `check.sh` flattens every import into one namespace, so run
   `python3 coq/resolve_deps.py F.v` and count repeated top-level names before writing the file.
   The Satiated chain and the Banach chain shared `dotp`/`vsub` and four helpers; renaming the
   Satiated side (`sdotp`/`svsub`, `sgm_`, `sdl_`, `shp_`) was the fix (step 6l). Put lemmas
   that both chains need in a file that imports neither (`SoftmaxQueryBounds.v`).
2m. **A composition "joined in prose" usually needs the half of a hypothesis that the file left out,
   and the composition belongs to the same pass that finds it.** 2026-10-30, two cases:
   - **Proposición 24 + existence** (`Proposicion24Closed.v`). The recursion took the equilibrium
     as a premise (⟨C⟩_w = 0). The existence file proved ∇φ = W_qᵀ⟨C⟩_w/T = 0. Going from one to
     the other needs W_qᵀ injective, and the files carried only a left inverse of W_q. «W_q
     invertible» has two halves: state both. Also, the existence file's quantitative side
     conditions (an operator bound on W_q, a bound on every key index) are derivable. Get the
     first from `rc_frobenius`. For the second, truncate the keys past n: indices past n never
     enter the behavior. Don't add them as hypotheses.
   - **Observación 9 + Observación 16** (`CubePushResponse.v`). The two lived in different
     representations: softmax over nat-indexed regions vs Fourier lists on the cube. No bridge
     between them was needed. On cube keys E_a[χ_U] = ∏_{l∈U} tanh(t·a_l) for **any** real query,
     so a derivative in the query is a one-variable tanh derivative (`mytanh_derivable`), and the
     covariance, the flip difference and the derivative all factor through the same "other
     coordinates" product. **Before importing multivariate calculus, check whether the
     representation already reduces the derivative to one variable.**
   - **Read the definition, not the earlier plan.** The relation between two parts of the theory
     is a claim. «The residual update is the soft version of replacement» was false: they are two
     wirings of one read b(T), with fixed points b = p and b = 0. A result that depends only on
     b(T) transfers between the wirings; one about the dynamics does not.

2n. **A ⊢ on a stochastic statement needs a stochastic proof.** 2026-10-30: Proposición 2 says
   E[γ̂] = γ(ξ) with zero-mean measurement errors, and `Pursuit.v` proved only the noiseless
   mean-value step. The fix needed no probability library: take the expectation as an abstract
   linear operator (E of a sum, E of a scalar multiple, E of a constant) on a sample type, and
   zero-mean errors as two hypotheses; linearity does the rest (`Proposicion2NoisyProbe.v`). The
   same file turns the paper's «sesgo O(Δv) fijado por u''» into a theorem with the mean-value
   theorem applied to u'. Before trusting a ⊢, compare the objects of the paper's statement with
   those of the Coq statement, one by one.
   **Probability, the same way (2026-11-07, Corolario 8):** add monotonicity to the abstract E and
   a probability is the expectation of an indicator (`if Rle_dec … then 1 else 0`), so Chebyshev is
   one `HE_mono` step and the variance of an average is an induction with one cross term
   (`RepeatedProbeChebyshev.v`). `E` of equal functions needs no functional extensionality: it
   follows from monotonicity both ways. Run `About <theorem>` after the proof: a Section hypothesis
   the proof never used is dropped there, and it should be dropped from the header too (`HE_const`
   was). **And localize a global hypothesis**: Coq asked `derivable_pt_lim u x` for every `x`
   while the statement says $C^1$ on $[v_1,v_2]$. `MVT_cor2` takes the derivative only on the
   closed interval, so the local version is the same proof (`proposicion2_noisy_local`).
2o. **«Conditional on the existence of the structure» can be vacuous: test the one-point model.**
   2026-11-06, Lema 3 and Definición 11 (`CliffordModelGeneralM.v`). `CliffordActionGeneralM.v`
   postulated $\mathrm{Cl}(m,0)$ by 19 `Hypothesis` lines, and the rows read «◐, conditional on
   existence». But `Cl = unit` satisfies all 19, and there the identity says $0=0$. So existence
   was never the content. Independence of the basis is: then $\tfrac12(Bv-vB)$ *determines*
   $\iota(B)v$. Before closing a «postulated structure» gap, plug in the trivial model and see what
   the theorem still says. Then prove the missing content with a **linear coordinate functional**
   that gives a Kronecker delta on the basis (`cm_coef`, `cm_bcoef`), which needs no basis theorem
   and no quotient. The construction that kept Leibniz equality, so no functional extensionality:
   a type by `Fixpoint` on the dimension, $A_0=\mathbb R$, $A_{n+1}$ = a record of four $A_n$ (2×2
   matrices), generators $f_0=\begin{psmallmatrix}0&1\\1&0\end{psmallmatrix}$,
   $f_{j+1}=\mathrm{diag}(e_j,-e_j)$. Each law is one induction whose step is `simpl; f_equal`
   plus the laws below it. Traps:
   - `simpl` reduces through a Section `Let N := S m`, and expands every model operation into its
     record. Use `cbn [Clsum sum_f_R0 pred]`, or rewrite with the generic `Clsum_S`, and
     `unfold N` before rewriting with a lemma stated for `S m`.
   - Unfold a definition that sits inside a `Fixpoint`'s body (`cm_opp` inside `cm_gen`) **after**
     `simpl`, then `simpl` again. Before, there is nothing to unfold.
   - `Let N` is a top-level name for the stdlib-collision guard, and `N` is the stdlib's binary
     naturals. Name Section abbreviations with the file's prefix (`cmN`).
   - `andb_true_r` needs `Require Import Bool`; `lift_restore` takes its Section's `m` explicitly.
   - Raising a row to ⊢ moves every copy of its mark (2p adds the ledger's own copies): Apéndice O (the §1.1 map of contents was cut on 2026-11-07)
     («(Definición 11, Apéndice M.1, ◐)»), the verification table, `TEST_SUMMARY.md` and
     NUCLEO. `test_inline_body_marks_match_apendice_o` catches the body copies; run
     `tests/test_coq_table_drift.py` right after the edit.

2p. **«The chain is scalar, the statement is in $\mathbb R^n$»: check what the scalar chain takes as
   hypotheses.** 2026-11-06, Apéndice K.14 (`ConstantStepTrackingVector.v`). The scalar files took
   the two error recursions ($\delta_{k+1}\le(1-\tfrac c2\eta)\delta_k+\eta_sB$, and the one for
   $e_k$) as hypotheses. So the vector case was not a new proof: derive those recursions from the
   iteration in $\mathbb R^n$ (triangle inequality), and feed them to the scalar chain unchanged. The
   one analytic step, Euler truncation in $\mathbb R^n$, goes by **projection onto the error**:
   $\varphi(u)=\langle w,\theta(u)\rangle+u\langle w,\bar g(\theta(t))\rangle-A(u-t)^2/2$ with
   $w=\tau$, so a scalar mean value theorem and Cauchy–Schwarz give $\|w\|^2\le\|w\|M_2h^2/2$ with
   the same constant. Writing the recursion out found **a hypothesis the paper used without stating
   it**: $L_{x^*}$ is applied at the iterates $\theta_k$, so they must be in $K$. Derive it, don't add
   it: take $K$ as the tube of radius $r_\theta$ around the trajectory, and induct. Assume the iterates
   in $K$ **only up to $N$** in the Section, and make the bound reach $N+1$ (the bound for
   $\theta_{k+1}$ uses only iterates up to $k$). Then a closing induction removes the hypothesis.
   Traps:
   - Every mean value theorem of the stdlib (`MVT`, `MVT_cor1`, `MVT_cor2`, `Rolle`,
     `derive_increasing_interv`) uses `classic`. Name the result in Apéndice O.1's disclosure (§6.4 until 2026-11-07).
   - After a Section closes, each definition takes only the variables it uses (`ksv_bound` lost
     `n`). Do not write positional argument lists. Use `apply (lemma explicit-vars) with (N := k);
     try assumption`, and print `About lemma.` from a truncated copy of the file when unsure.
   - `set (tj := …) in *` does not fold a hypothesis written in another form
     ($(\mathrm{INR}\,j+1)\eta_s$). Assert the folded form before the `set`.
   - `replace (Nat.leb j k) with true` leaves `if true then … else …`, which `apply` does not
     reduce. Add `cbv iota`. And `unfold f at 1` hit the wrong occurrence again; unfold
     everything, then `destruct (Nat.leb_spec …)`.
   - Radii in the paper are $r_\bullet$, never a bare $\rho$ (`OWNED` in
     `tests/test_paper_notation.py`).
   - **Ledger rows quote each other.** Teorema 1's row said «(K.14, ◐: …)» after K.14's row
     went ⊢. The inline-mark guard reads the body only, so
     `test_ledger_rows_quote_each_other_correctly` now reads the ledger.
2q. **A premise of the form `x = expr` can define the claim's own object.** 2026-11-25, Observación
   25: `freedom_product_is_the_step` took `rho = 1 - eta*mu` as a hypothesis, and its header and the
   paper called that rho «the multiplier of the slowest mode». The ⊢ covered algebra. The claim
   «γ(1−|λ|)≤η in every monotone game» was false: DG=[[1,3/2],[0,1]] has every step eigenvalue 1−η
   and margin 1/4. The fix was to prove what rho IS, by Cauchy–Schwarz on a slow mode
   (`one_step_tie_sharp`: every one-step contraction is ≥1−ημ for every η), and to say when the
   eigenvalue equals it (`asymptotic_tie_when_rotation_spares_a_slow_mode`). The counterexample went
   into the same file. Before marking ⊢, read every premise that names an object of the statement
   («the multiplier», «the margin», «the rate»), and prove it is that object.
3. **"Bold" does not mean "unverifiable."** If the honest route to closing something needs a
   multi-page symbolic computation with no Coq/CAS way to check it (this project's own
   example: the Hopf cubic coefficient, needing third-order Taylor terms of an unknown
   sign), that's a sign to say so and redirect, not to grind through it by hand and hope.
   Prefer a route that stays inside what `check.sh` can confirm.
4. **Scratch first, iterate, then port.** Write to a `ZZZ`-prefixed scratch file in
   `coq/theories/`, run `./coq/check.sh theories/ZZZWhatever.v` after every real change (not
   after a whole file), fix based on the actual error text, then copy the verified content
   into the real filename and delete the scratch file. Never trust a `Qed.` you haven't run
   `check.sh` against this session — a source doc's own "0 Admitted" claim is unverified
   until you've compiled it yourself.
5. **Known jsCoq/WASM failure modes, hit repeatedly across sessions — check these before
   assuming a bug is exotic:**
   - `nra`/`lra` cannot multiply two hypotheses together (e.g. derive `0<c*eta` from
     `0<c` and `0<eta`) — that's nonlinear; `assert` the product fact explicitly via
     `Rmult_lt_0_compat`/`Rmult_le_pos` first, then `lra` can use it as a linear atom.
     Same failure mode, subtler form: if hypothesis `HA` contains an atom `k*X` and a
     separate fact relates `X` to `Y` linearly, `lra` cannot derive anything about `k*Y` —
     it never multiplies out; compute the scaled relation as its own `assert` first.
   - `intros i _` silently discards a hypothesis (commonly `i <= k`) that a later
     `lia`/`apply` needs — use `intros i Hi` and reference `Hi` explicitly unless truly
     unused. Bit this project twice in one proof before being caught.
   - `unfold X at 1` (or any positional `unfold`) unfolds the OCCURRENCE at that position
     in the CURRENT goal — if an earlier tactic already changed how many times `X` appears
     or in what order, the position shifts and `at 1` silently unfolds the wrong instance.
     Prefer unfolding by name without a position when there's any doubt, or re-check the
     goal's literal shape right before the `unfold` rather than assuming it from three
     tactics back.
   - Bare `apply derivable_pt_lim_mult`/`_plus` sometimes can't decompose the goal's
     function into `f*g`/`f+g` (higher-order unification ambiguity) — and supplying
     explicit function arguments sometimes *also* breaks it, because the lemma's stated
     conclusion uses a `(f*g)%F`/`mult_fct` wrapper that doesn't unify against the goal's
     plain `Rmult`/`Rplus`-headed form. No single fix works every time; if one form fails,
     try the other before concluding the lemma is unusable, and prefer composing already-
     proven derivative lemmas (`derivable_pt_lim_comp` with a helper like `affine_deriv`)
     over rebuilding the same product/sum shape from primitives each time.
   - `rewrite <- (Rmult_1_r 1)` (or any rewrite targeting a bare literal like `1` or `0`
     to reshape a goal) is ambiguous when that literal appears elsewhere in the goal too —
     it can silently rewrite the wrong occurrence. State the target shape as an explicit
     `assert` instead of rewriting into it.
   - A `Lemma`/`Definition` inside a `Section` gets exactly the section variables it
     *transitively uses* prepended when the section closes — not the full section variable
     list. Calling it from another file needs the minimal actual dependency list, not a
     copy-paste of every `Variable`/`Hypothesis` in that section; check by attempting the
     call and reading which argument the type error lands on.
   - Naming a local variable the same as a type in scope (e.g. a real number called `R`)
     shadows the type itself and breaks every later type annotation in that region —
     distinctive tell: an error like "term X has type Y which should be Set/Prop/Type."
   - `Susc_deriv_le`-shaped lemmas: when a positional argument list to an imported theorem
     mismatches (wrong count/order after minimal-dependency generalization), switch to
     `apply LemmaName; assumption` / `apply LemmaName with (x:=...)` and let unification
     infer the rest from the goal, rather than guessing the exact positional order. Faster
     than guessing: append `Check LemmaName.` to the `resolve_deps.py`-flattened source and
     run it through native `coqc` (`eval $(opam env --switch=libertad-coq --set-switch)`,
     append `\n` before appending if the resolved file lacks a trailing newline, else the
     new command merges onto the last source line and gives a bogus syntax error) — prints
     the exact post-flatten signature, generalized over only the section variables the
     lemma actually transitively uses, in declaration order, dropping any that aren't.
   - `unfold a, b` (or any multi-name `unfold`) runs ONE PASS PER NAME, IN LIST ORDER — not
     iteratively. If unfolding `b` reveals a fresh occurrence of `a` (e.g. `dist2 := nsq
     (vsub _ _)`), `unfold nsq, dist2` leaves that new `nsq` un-expanded because `nsq`'s
     pass already ran; `nra`/`lra` then fails on it with "Cannot find witness" (two
     propositionally-equal terms treated as different opaque atoms). Fix: order so names
     that REVEAL others come first — `unfold dist2, nsq`.
   - `field; lra` on an identity like `2/L = 2*r` (`r := 1/L`) can fail with "Cannot find
     witness" when `L` sits behind a local `set`-bound abbreviation rather than a bare
     `Variable`, even with the positivity hypothesis in context. `unfold r, Rdiv; ring`
     sidesteps it: division is just multiplication by an opaque `/L` atom for `ring`, so no
     nonzero-ness side condition is ever needed for this identity shape.
   - Writing a query-point/threshold asterisk in prose inside a `.v` file's comment —
     `i*)`, `T*)`, any `<name>*` immediately followed by a closing paren — creates the
     literal substring `*)`, closing the Coq comment mid-header. Everything after becomes
     "code" and fails with `[Error] Syntax error: illegal begin of vernac`, with an error
     location that points at generic `ToplevelInput`, not the real offending line — useless
     for direct localization. Bisect the header against `check.sh` (half, then quarter,
     etc.) to isolate the line, since visual review of quote-balance alone won't catch it
     (this is a different bug from the quote-spanning-lines "comment-terminator-in-string"
     warning below — no quotes involved, just a bare `*` before `)`). Prevention: `grep -n
     '\*)' file.v | grep -v ' \*)$'` finds any `*)` not sitting cleanly at line-end, before
     trusting a `Qed.` you haven't run `check.sh` against. Fix: write `istar`/`Tstar` or
     similar in comments, never `i*`/`T*` immediately before `)`.
   - `assert (H : T) := term.` (supplying a term directly alongside an explicit type
     annotation) is NOT valid Coq syntax — it fails as a genuine parser error
     (`[ltac_use_default] expected after [tactic]`), not a tactic failure, so the usual
     "read the goal state" debugging instinct doesn't help. Use `pose proof (term) as H.`
     instead when you already have the proof term and just want to name it.
   - `rewrite H` (for `H : a = b`) only fires when `a` — the LEFT side of `H` — appears
     literally in the current goal. If the goal actually contains `b` (the fact is true
     but stated in the direction you don't currently need), the fix is `rewrite <- H`,
     not restating `H` differently. "Found no subterm matching" on an `H` that looks
     obviously relevant is often just this — check the rewrite direction before assuming
     the goal shape is wrong.
   - `let x := expr in ...` inside a `Lemma`/`Theorem` statement is not reliably unfolded
     by `simpl` alone, so later tactics written in terms of the underlying `expr` can fail
     to match anything (the goal still shows the opaque local name `x`). Writing the raw
     expression directly in the statement, with no `let`-binder, sidesteps the ambiguity
     entirely rather than debugging whether/when a given tactic unfolds the binder.
   - `nra` tampoco deriva el signo de un producto de **tres** factores a partir de los
     signos por separado (`eta>0`, `m<0`, `tanh>0` ⊬ `eta*m*tanh<0`). Es el mismo fallo
     que el de dos factores ya listado arriba, un escalón más: hay que encadenar dos
     `assert` —primero `eta*m<0`, después `eta*m*tanh<0`— y recién ahí `lra`. Aparece
     apenas se combinan un paso, un coeficiente con signo y una función acotada, que es
     la forma de casi todo criterio de estabilidad de este proyecto.
   - `derive_increasing_interv` pide la derivabilidad **global** (`derivable f`, no
     `derivable_pt` en un punto) y positividad **estricta** en el intervalo ABIERTO. Dos
     consecuencias prácticas: (i) hay que envolver el lema puntual del proyecto en un
     `Lemma f_derivable_fn : derivable f. Proof. intro x. exists (<derivada>). apply
     f_derivable. Qed.`, y recuperar el valor con `derive_pt_eq_0`; (ii) el lema es sobre
     un `[a,b]` fijo, así que para monotonía en TODO $\mathbb{R}$ se instancia con
     `a := x - 1`, `b := y + 1` y se descargan las inclusiones con `lra`. Si la derivada se
     anula aunque sea en un punto (caso típico: $g'=\tanh^2$ en 0), el lema **no** aplica
     y hay que ir por `MVT_cor1` — ese fue exactamente el reparto entre
     `TanhBoundGlobalContraction.v` (MVT) y `UniformDecreaseRate.v` (derive_increasing).
   - Para pasar de monotonía **estricta** (`x < y -> f x < f y`) a la no estricta
     (`x <= y -> f x <= f y`), que es la forma que casi siempre pide el goal, no hay lema
     directo cómodo: `destruct (Rle_lt_or_eq_dec _ _ H) as [Hlt | Heq]` y se resuelven las
     dos ramas por separado (`left; apply mono` / `right; rewrite Heq; reflexivity`).
   - `Rabs_eq_0` **no existe** en este bundle (misma familia escasa que `Rdiv_*`). Para
     `Rabs x <= 0 -> x = 0`, no hay lema directo: se prueba a mano con
     `destruct (Req_dec x 0)` y `Rabs_pos_lt` en la rama negativa. Conviene tenerlo como
     helper de nivel superior una sola vez y reusarlo, en vez de repetir el destruct.
   - Al portar un scratch a su archivo definitivo con `body.split("\n",1)[1]` para pegarle
     una cabecera, se descarta la PRIMERA LÍNEA — que en un scratch sin cabecera es el
     `Require Import`. El síntoma es desconcertante (`[Error] Scope R_scope is not
     declared.`) y no apunta al import que falta. Verificar que el `Require` sobrevivió
     antes de suponer un problema de scopes.
   - `Rdiv_neg_pos` **no existe** en este bundle. Para `p<0`, `s>0` ⟹ `p/s<0`:
     `unfold Rdiv; assert (0 < /s) by (apply Rinv_0_lt_compat; lra); nra`. Conviene
     probar el nombre antes de asumirlo: la familia `Rdiv_*` está mucho menos poblada que
     la `Rmult_*`.
   - **`derive_increasing_interv` exige derivada ESTRICTAMENTE positiva** (`0 < derive_pt`),
     así que no sirve para "g es no decreciente" cuando la derivada se anula en un extremo
     —el caso típico: `g(x)=x-tanh x` tiene `g'(0)=0`—. La ruta que sí funciona es
     `MVT_cor1`: da `g b - g a = g' c * (b-a)` con `a<c<b`, y con `g a = 0` y `g' >= 0`
     basta. Ambos nombres existen en este bundle; el error es elegir el primero.
   - **`Rabs_right` pide `r >= 0`**, y en una contracción con sobrepaso eso es *falso*:
     con `1 < eta*c/s < 2` el mapa cruza el punto fijo y `F(p)` cambia de signo, aunque
     `|F(p)| < |p|` siga valiendo. Usar `Rabs_def1` (`x < a -> -a < x -> Rabs x < a`), que
     no supone el signo. Coq rechaza el atajo, pero el síntoma es una condición lateral
     que no cierra, no un error de tipo — fácil de leer mal como problema de táctica.
   - **Los fallos de CARGA del motor jsCoq son intermitentes, y mienten sobre su causa.**
     Tres firmas vistas el mismo día sobre archivos que verifican limpio al re-correr:
     `Cannot load Coq.Program.Basics: no physical path bound to Coq.Program`, `Cannot find
     library Coq.Reals.SplitRmult in loadpath`, y `Anomaly "... DynLinkFailed(".../
     ring_plugin.cma")"`. Ninguno es un problema de dependencias, de tácticas ni de orden de
     `Require` — esa fue la primera hipótesis, se «confirmó» con un experimento que pasó por
     casualidad, y era falsa. **Antes de diagnosticar, re-correr `check.sh` una segunda vez.**
     Sólo si el error persiste vale la pena mirar la cadena de `Require`. Corolario para el
     suite: `tests/test_coq_check.py` reintenta ante estas firmas y sólo ante ellas.
   - `apply <iff> in H` puede elegir la **dirección equivocada**. Con
     `L : forall x, f x = 0 <-> x = 0` y `H : f (p/s) = 0`, `apply L in H` unificó contra el
     lado *derecho* (`?x = 0` con `?x := f (p/s)`) y dejó `f (f (p/s)) = 0`. El síntoma es un
     «Found no subterm matching» que menciona un término **que uno nunca escribió** — señal
     inequívoca de esto, no de un goal mal formado. Fijar la dirección a mano:
     `apply (proj1 (L arg))`.
   - `apply L; assumption` falla con **«Unable to find an instance for the variable X»**
     cuando `L` tiene una variable que aparece sólo en sus HIPÓTESIS y no en su conclusión
     (caso real: el índice `j` de la región perturbada en `value_gain_local_abs` — la
     conclusión habla del valor de `b`, no de cuál región se movió). La unificación no puede
     inventarla desde el goal. Instanciarla a mano: `apply (L a b c d j); assumption`. Es un
     error distinto del de aridad ya listado: acá el orden de argumentos es correcto, lo que
     falta es un argumento que el goal no determina.
   - `nra` de este bundle **no** deduce solo que un cuadrado es no negativo:
     `0 <= (a-d)*(a-d)` falla con «Cannot find witness». Darle el signo a mano en un lema
aparte —`destruct (Rle_lt_dec 0 (a-d)) as [Hp|Hn]; nra`— y después usar `lra`. Misma
      familia que las otras entradas de `nra` de esta lista: el motor no factoriza ni
      reconoce formas, hay que entregarle el hecho.
    - `inv_from_product` (r*y=1, r<>0 => /r=y) concluye en la forma `/r = y`; si el goal
      es `y = /r` (p. ej. `exp(-a) = /exp(a)` vía `exp(0)=1`), `apply` falla con
      «Unable to unify» — `symmetry` primero, no un lemma distinto. (2026-09-23,
      `ExpMinusHalfInv` en la instancia Regla 30.)
    - `unfold Rplus` es un error de OPACIDAD en `Coq.Reals` (`Rplus` no es unfoldable);
      para positividad de una suma lineal usá `lra`/`nra`, no `unfold`. (2026-09-23.)
    - `field` tras una doble `rewrite` de los dos lados a una forma común deja las
      condiciones de no-nulado del denominador como submetas: cerrarlas con
      `repeat split; nra` exige tener el signo del denominador COMPLETO como hipótesis
      previa (`0 < den1 + den2`), separado en sus dos mitades — `nra` solo no deriva
      `0 < x^3 + 3x + 3/x + 1/x^3` desde positividades parciales. (2026-09-23.)
    - **`check.sh` aplana: sólo inlinea `Require Import Libertad.X`, y todo cae en UN espacio
      de nombres.** Dos consecuencias que `coqc` nativo no ve (2026-10-24,
      `ExplicitRepellerRadius.v`): (i) `Require Libertad.X.` sin `Import` más un alias
      `Module FD := Libertad.X.` y nombres calificados `FD.foo` compila nativo y se rompe en
      WASM (la línea no se inlinea, y la calificación de un módulo con `Section` no se quita);
      (ii) dos dependencias que definen el mismo auxiliar de nivel superior no pueden
      importarse juntas — `FluctuationDissipationGeneralDirection.v` y `BendixsonGeneralDim.v`
      repiten `sum_f_R0_ext`/`_scal`/`_plus`/`_minus` y `mv`. Salida: importar una sola y
      re-derivar lo poco que falte con un prefijo propio (`rdot`, `rcauchy_schwarz`, …).
      **Chequeo barato sin jsCoq**: `python3 coq/resolve_deps.py F.v > flat.v && coqc flat.v`
      reproduce el aplanado; correrlo antes de `check.sh`, sobre todo si el suite está
      corriendo y no se puede lanzar el checker WASM en paralelo.
    - `transitivity X` sobre una meta `a <= b` compila con `coqc` nativo y en el jsCoq del
      bundle falla con «The relation Rle is not a declared transitive relation»: el stdlib
      viejo no registra `Rle` como `Transitive`. Usar `apply Rle_trans with X` (o
      `Rle_trans _ X _`). `transitivity` sobre igualdades sí funciona en los dos.
      (2026-10-24, `Ccross_unit`; el aplanado nativo no lo atrapa, sólo `check.sh`.)
    - **Un enunciado con orden de metas incierto**: si `apply L; try lra` deja varias metas y
      cada viñeta supone un orden, una viñeta recibe la meta de otra y `lra` falla con
      «Cannot find witness» aunque el hecho esté a mano. Probar las cotas ANTES con `assert`
      y cerrar con `apply L; assumption` — no depende del orden.
    - Generando Coq desde Python, `/\` al final de una línea dentro de un string NO crudo
      (`'''...'''`) es una continuación de línea: la conjunción y el salto desaparecen y Coq
      ve `A / (B)` («has type Prop while it is expected to have type R»). Usar `r'''...'''`.
    - `unfold x` sobre un nombre introducido con `set (x := …)` y después `ring` dio «not a valid
      ring equation» con una meta que impresa era una ecuación correcta. Al revés funciona:
      `change (sum_f_R0 (fun i => …) n) with x` para doblar cada suma en su nombre, y recién ahí
      `ring`/`field`. Imprimir la meta (`Show.` en un recorte del archivo) antes de adivinar.
      (2026-10-24, `cv_moment_positive`.)
    - `field` deja a veces UNA condición lateral en conjunción (`sS <> 0 /\ dS <> 0`), y
      `apply Rgt_not_eq` falla con «Unable to unify "?M = ?M -> False" with "_ /\ _"». Tener
      lemas `X_neq : X <> 0` y cerrar siempre con `field; repeat split; auto using X_neq, …`,
      que sirve tenga la meta una condición, varias o ninguna. (2026-10-24, simplex.)
    - Después de `rewrite (rdot_lemma k x)`, una suma aparece **eta-reducida**,
      `sum_f_R0 (Csimp k) n`, no `sum_f_R0 (fun j => Csimp k j) n`. Un lema enunciado con el
      lambda no encuentra el subtérmino («Found no subterm matching»). Enunciar los lemas de
      suma en la forma eta-reducida cuando el sumando es una aplicación parcial.
    - `Rmult_le_0_r` **no existe** en este stdlib (dos veces el 2026-10-25). Para `x <= 0` y `0 < y` ⟹
      `x * y <= 0`: `assert (x * y <= 0 * y) by (apply Rmult_le_compat_r; lra)` y después `lra`.
      Y en una fila de tabla para un resultado que queda ◐, abrir con ◐ aunque la parte nueva sea ⊢:
      `test_coq_table_drift.py` compara la marca inicial con el Apéndice O.
    - `exp_ineq1` cambió de firma entre stdlibs: `0 < x -> 1 + x < exp x` en el jsCoq del
      bundle, `x <> 0 -> …` en el de opam. Un `exact Hp` compila en uno y no en el otro.
      Portable: `apply exp_ineq1; (lra || (apply Rgt_not_eq; lra))`. (2026-10-25.)
    - `field` normaliza el denominador a una forma propia (`E + n` aunque el objetivo diga
      `n + E`), y una condición lateral sin la forma exacta falla con «Cannot find witness».
      Tener a mano todas las formas como hipótesis y cerrar con `field; repeat split;
      assumption`. (2026-10-25, `eps_times`.)
5b. **A `.v` file is hard data: its comments describe the mathematics, never the paper**
   (STYLE_GUIDE §XXV, author 2026-11-06). Write «the action identity», not «Lema 3»; «the
   two-timescale iteration», not «Definición 7»; and never «the paper says». Which paper result a
   file backs is recorded one layer up, in Apéndice O, `sources/coq-verification-table.md` and
   `coq/TEST_SUMMARY.md`. `tests/test_layers.py` holds the files that still name the paper under a
   ceiling that only goes down; a new file adds none. Theorem identifiers that carry a paper label
   (`proposicion24_ii_state`, and 2026-11-06's own `lema3_action_model`, `k14_tracking_vector`) are
   an accepted residue: the paper and the tables cite them, so renaming breaks those citations. Prefer
   a mathematical name for a new theorem.
6. **Register everything once it compiles — this project has independently rediscovered a
   missed registration as a gap three times**: `git add` the new file (staging only; committing is
   the author's call), since on 2026-11-26 twelve registered theories were untracked and a clean clone
   would not build (`test_every_registered_theory_is_tracked_by_git`); `coq/_CoqProject` (or
   `coq/_CoqProject.native` for a file in `coq/theories_native/`), `coq/TEST_SUMMARY.md`,
   `sources/coq-verification-table.md` (new row or updated existing row — check whether the
   gap already has a row before adding a duplicate), and — if the file ships in the browser
   bundle — `analysis/build_coq_web.py`'s `ALL_THEORIES` list, plus `HAS_DEPS` when it has a
   `Require Import Libertad.*`. **A file that takes over a paper row from a predecessor that
   is in `ALL_THEORIES` ships too.** Miss of 2026-10-24: `ExplicitRepellerRadius.v` replaced
   `PsdRepeller.v` as the carrier of Observación 8. The port script registered it in three
   places and left it out of the bundle, so readers could interact only with the weaker,
   superseded proof. (`coq/README.md` does not list theory files, so it is not a
   registration point.) **Check coverage after the port, don't assume it**:
   `for f in coq/_CoqProject coq/TEST_SUMMARY.md sources/coq-verification-table.md analysis/build_coq_web.py; do printf '%s ' $f; grep -c NEW.v $f; done`
   — every count must be ≥ 1, or say why not. **When a paper edit is caught by a guard late,
   or slips past one, widen the guard and inject the neighbouring form** (STYLE_GUIDE §XXI).
   2026-10-24: the bis/ter guard only matched «Observación», so «Corolario 2bis» lived for two
   months; the guard for the old letter `K` matched `K:=W_qW_v` but not `uᵀKu`, which survived in
   Proposición 24(iii). Update the
   paper's own honest-scope sentence to match precisely: not overclaiming (the whole
   theorem isn't closed just because a piece of it is) and not underclaiming (stale "not
   mechanized" language left after the gap actually closed). Update `TODOS.md` with what
   closed, what debugging lessons were new, and what's still open — future sessions read
   this before re-deriving the same fix.
6a. **El chequeo de `*)` en comentarios tiene un hueco conocido.** `grep -n '\*)' f.v |
   grep -v ' \*)$'` NO alcanza: una línea con un `*)` temprano que además termina en ` *)`
   queda filtrada, y este proyecto cayó exactamente en eso escribiendo `F(x*)` dentro de un
   comentario. Usar `awk '{n=gsub(/\*\)/,"*)"); if(n>1) print NR": "$0}' f.v`, que marca
   cualquier línea con más de un `*)`. El síntoma sigue siendo el inútil `[Error] Syntax
   error: illegal begin of vernac` apuntando a `ToplevelInput`.

6b. **Cuidado con los backticks al registrar desde bash.** Varias de estas
   registraciones se hacen con un heredoc de Python dentro de `bash`. Si el heredoc va
   SIN comillas (`<<PYEOF`, necesario cuando hay que interpolar `$T`/`$L` del shell),
   bash ejecuta como comando todo lo que esté entre backticks — y los nombres de lemas
   en Markdown van entre backticks. El resultado es una fila con los nombres
   **silenciosamente borrados** y un `command not found` que es fácil pasar por alto
   entre la salida. Dos salidas: escapar cada backtick (`\``) o —mejor— calcular los
   números en Python y usar heredoc citado (`<<'PYEOF'`). Verificar siempre con un
   `grep -c '<nombre_de_lema>'` sobre el archivo escrito.

6c. **Detectar prosa corrompida por expansión de variables de shell.** El modo de fallo 6b
   (heredoc sin comillas) no sólo borra backticks: **expande `$K`, `$c_V`, `$T`, `$D_Eb`
   como variables de shell**, y en `sources/coq-verification-table.md` dejó `$K/T^2$`
   como `(/T^2$`, `$c_V$` como un `$` suelto y `$T\to\infty$` como `103<TAB>o\infty$` — un
   número de línea incrustado en la prosa, sin que nada fallara. El detector que funciona
   es buscar **TABs** en los `.md` de prosa: `grep -rlP "\t" sources/*.md coq/*.md`. El
   chequeo de paridad de `$` por línea **no** sirve: las filas largas de la tabla envuelven
   y dan paridad impar legítima. Reconstruir desde la fila gemela de `coq/TEST_SUMMARY.md`,
   que suele estar intacta, y escribir siempre con heredoc **citado** (`<<'PYEOF'`).
6d. **Marcar toda identificación IMPORTADA de la que dependa una conclusión — y cerrarla
   antes de que se propague.** Caso real del 2026-09-04: un resultado matricial (contención
   ⟹ antisimetría ≠ 0) se leyó como «la contención fuerza el régimen Reina Roja», apoyándose
   en la identificación *antisimétrica = rotación* que el proyecto usa como vocabulario. Se
   persistió **marcada** como importada/no verificada, con un «no citar hasta cerrar». Al
   cerrarla al día siguiente resultó **falsa** a signo común: en 2×2 la identificación es el
   **discriminante**, hace falta $\alpha^2>s^2+((a-d)/2)^2$, y el reparto de la contención
   tiene $bc>0$, o sea nunca rota. La marca evitó que la afirmación llegara al paper. Regla:
   si una conclusión depende de una identificación que **no** verificaste en la misma pasada,
   márcala en el archivo, en la tabla y en la nota persistida — y ciérrala pronto, porque la
   experiencia de este proyecto es que a veces la identificación no aguanta.
6e. **Dos símbolos con el mismo rol narrativo pero distinto referente formal.** Caso real
   del 2026-09-04, atrapado justo antes de escribirse: un criterio sobre las entradas fuera
   de diagonal `b,c` de un Jacobiano parecía confirmado por el testigo RR2 de
   `RedQueenIndependence.v` (`a0=-11/10`, `c0=9/10`, signos opuestos). Pero `a0,c0` ahí son
   **parámetros del modelo LQ**, no entradas del Jacobiano — mismo papel en la prosa («los
   dos parámetros cruzados»), referente formal distinto. Verificado a mano, `RR2_LQ` **admite**
   `a0*c0>0` (`a0=1/10`, `c0=21/10`), o sea la lectura habría sido falsa. Antes de usar un
   testigo ajeno como confirmación, comprobar que sus símbolos son **el mismo objeto** que los
   tuyos, y buscar un contraejemplo dentro de su propia definición. El puente honesto suele
   estar un nivel más arriba (acá: la identidad de anillo entre `(a-d)^2+4bc` y `tr^2-4det`).
6f. **Si la pregunta es de SIGNO, no toques derivadas: usá secantes.** Dos veces el mismo día
   (2026-09-04) una pregunta sobre signos del Jacobiano se contesto entera con diferencias
   finitas. Primero con una instancia **afin** (entradas exactas, todo cierra con `ring`), y
   despues sin ni siquiera afinidad: con `f`, `g` solo **estrictamente monotonas**, el
   producto de las dos secantes cruzadas ya es negativo — que es el criterio completo. Cero
   `derivable_pt_lim`, cero de la familia de errores que esa maquinaria arrastra en este
   bundle. Regla: preguntar primero si el enunciado se puede escribir con **diferencias**; el
   paso a derivadas suele ser innecesario, y cuando es necesario conviene saber que se esta
   pagando por algo (y que en el limite el signo estricto puede degenerar a `>=`).
6g. **Si un resultado compara MAGNITUDES de cosas distintas, preguntar SIEMPRE «¿con qué vara
   se miden?».** Caso real del 2026-09-04, encontrado por revision adversarial despues de que
   el resultado ya estuviera persistido como impacto sobre el nucleo: la asimetria de
   contencion (factor R entre las dos ganancias cruzadas) resulto ser un artefacto de medir el
   desplazamiento en norma del **maximo**; en L1 (desplazamiento total) las dos ganancias
   **coinciden** y la asimetria desaparece entera. Los teoremas seguian siendo ciertos —eran
   sobre cantidades abstractas— pero la LECTURA era relativa a una eleccion de norma que nunca
   se habia declarado. Antes de persistir «X tiene R veces mas que Y», escribir explicitamente
   la norma, y probar el resultado en al menos una norma alternativa para ver si sobrevive.
6h. **`classic` NO esta disponible en este bundle.** Para pasar de «no vale para todos» a
   «existe un contraejemplo» sobre los reales, usar la **decidibilidad** (`Rlt_dec`) y hacer
   **busqueda acotada** por induccion sobre el indice: sale constructivo, no pide axiomas y es
   igual de corto. Patron: un lema `(exists k, k<=n /\ P k) \/ (forall k, k<=n -> ~P k)` por
   induccion, y despues destructurarlo.
6i. **Inventario de «pesos»: este proyecto tiene VARIAS familias de coeficientes con el mismo
   papel narrativo y distinto referente formal, y confundirlas ya costo tres veces en un dia.**
   Al 2026-09-04 hay al menos: (a) pesos de ATENCION w_i (softmax, **suman 1** — esa
   normalizacion es lo que da los argumentos de suma cero); (b) coeficientes de TRANSPORTE
   m_i/s (**sin** normalizar, salen de la fila de M); (c) parametros del modelo LQ a0,c0 (no son
   entradas de Jacobiano); (d) las R **regiones** del entorno frente a las n=2 **coordenadas**
   de claves-cubo. Antes de componer dos resultados, comprobar que sus pesos son la MISMA
   familia; si no lo son, decirlo y NO componer.
6j. **`rewrite` de un lema cuya conclusion tiene un LAMBDA bajo `sum_f_R0` falla o dispara en
   el lugar equivocado — y el sintoma aparece DESPLAZADO.** Caso real del 2026-09-04: el error
   reportado fue «Tactic failure: not a valid ring equation» en un `ring` **posterior**, tres
   lemas mas abajo del `rewrite` que en realidad fallaba; bisecar el archivo fue la unica forma
   de localizarlo. La ruta que si funciona, y conviene usar desde el principio con sumas:
   `pose proof (lema instanciado) as H` + `cbv beta in H` (para normalizar la aplicacion del
   lambda) + `lra`, tratando cada `sum_f_R0` como un ATOMO. `lra` cierra cualquier reordenamiento
   lineal de sumas sin tocar su interior, que es justo lo que hace falta al descomponer formas
   cuadraticas en bloques.
6k. **Calling a stdlib lemma whose name the project also defines fails the suite, even when it
   is the lemma you meant.** 2026-10-25: `AggregateWedgeNormObservacion12.v` rewrote with the
   stdlib's `sum_plus` (Cauchy_prod). `DelayLyapunovGeneralKPlumbing.v` defines a `sum_plus`, and
   the name is in `coq/known-stdlib-collisions.txt`. So
   `test_colliding_names_resolve_to_the_project_not_the_stdlib` failed, and only in the one-hour
   authoritative run. Fix: call the stdlib lemma by a name that doesn't collide (`plus_sum` in
   PartSum states the same thing). Before porting, list the bare lemma names the proof uses and
   check them against the registry; that takes seconds:
   `grep -oE "[A-Za-z_][A-Za-z_0-9']*" NEW.v | sort -u | grep -xFf <(grep -v '^#' coq/known-stdlib-collisions.txt | sed 's/[[:space:]].*//' | grep .)`
   (every identifier, not only the first name after `rewrite`/`apply`: the first version of
   this grep missed `rewrite sum_cte, sum_plus`, `rewrite <- sum_plus`, `rewrite (sum_plus f g)`
   and `pose proof (sum_plus …)`, found by an independent check on 2026-10-25)
   — every name in the output must be a comment word, a local binder (`V`, `C1`), or a project
   definition the file imports on purpose; a name used as a lemma is the defect.
   Cheaper still: `pytest tests/test_stdlib_name_collisions.py` (about 30 s) before starting the
   full run.
6l. **Sweep a theory count with the guard's own regex, not with the phrase you remember.**
   2026-10-25, run 8: I bumped «216 teorías» → 217 everywhere, but README.md line 197 said
   «216 + 39 teorías». My grep for «216 teorías» missed that form, and the one-hour run failed
   on `test_theory_counts_in_docs_match_coq`, whose regex is `\b(\d{3})(?: \+ \d+)? teor[ií]as\b`.
   Before the full run, sweep with `grep -rnE "\b<old>\b" --include=*.md .` (skipping `reviews/`),
   then run the cheap count and drift guards: `pytest tests/test_paper_restated_facts.py
   tests/test_coq_table_drift.py tests/test_guards_are_healthy.py tests/test_doc_refs.py
   tests/test_stdlib_name_collisions.py tests/test_markdown_tables_are_wellformed.py`. They take
   under a minute, and they are the same guards that failed runs 7, 8 and 10. Run 10 failed on a
   table row that wrote $|\theta|^2$: inside a Markdown table every bar is a cell separator, so
   write absolute values and norms as `\vert`/`\Vert` in any row of `TEST_SUMMARY.md`,
   `coq-verification-table.md` or Apéndice O. Run 16 failed in its first minute on
   `tests/test_acronyms_spelled_out.py`, because a new Apéndice O row said «una EDO»: add
   that guard and `tests/test_paper_readability.py` to the cheap list whenever paper prose
   changed, and write «ecuación diferencial», never the acronym.
   Add `tests/test_coq_header_qed_counts.py` whenever a `.v` gained or lost a `Qed`, and
   `tests/test_result_registry.py` whenever a `.v` or a row of the verification table changed: on
   2026-10-30 it was left out, and two mapping errors waited for a later full run (a scope remark
   in a row's first column mapped a file to the wrong result; a file named in a row's prose, not
   its Coq column, was mapped to nothing). Better still, run the whole non-Coq suite once. On
   2026-10-30 the authoritative run failed on it: moving 7 lemmas from
   `Observacion11FixedPointExists.v` to `SoftmaxQueryBounds.v` left its header at «28 Qed»
   (it has 21), and adding `o19_cov_explicit` left `Observacion19RealDynamics.v` at 68 (it has 69).
   **Two flattening traps seen the same day.** `check.sh` puts every inlined module in one
   namespace, so two dependencies that both define a top-level name cannot be imported together:
   `BivectorLagrange.v` and `SlowRuleGameLQ.v` both define `Dlq_pos`, `detJ`, `trJ`. Natively it
   compiles; flattened it fails with «already exists». Worse, natively the LAST import silently
   wins (`detJ a0 c0` resolved to BivectorLagrange's 4-argument `detJ`, caught only because the
   types differed). Before combining imports, intersect their names with
   `coq/known-duplicate-names.txt`; drop an import you only need one helper from and define the
   helper locally (MyopicNashFirstOrder.v's `p6_delta`).
   **When two modules repeat identical helpers and both must be imported, rename the copy in the
   module with fewer importers, with a prefix, in it and in its importers only.** Do NOT make it
   import the other module instead: that pulls in all of the other module's names. On 2026-10-25
   that route would have broken 8 of 10 importers of FluctuationDissipationGeneralDirection.v
   (`dotp`, `nsq`, `sum_f_R0_swap`). Measure first: intersect the other module's top-level names
   with each importer's names and its other imports. The prefix rename (`fdg_`, `jsb_vsub`) is safe
   when the importers take the names only from the renamed module. Then remove the module from
   the owner lists in `coq/known-duplicate-names.txt`; the guard now fails on a lost owner too.
   A new file moves more than the theory count: the total line count in Apéndice O.1, the count of
   files that declare `Hypothesis` (Apéndice O.1, guarded by `test_guards_are_healthy.py`), and, if it
   ships, the README's showcase count (`curaduría de N`). All four are guarded; run the list above.
   Edit those counts by PATTERN (`sed -E 's/\b218( \+ 39)? teorías/219\1 teorías/g'`), never by line
   number: an earlier edit in the same pass shifts the lines, and `sed '186s/…/'` silently misses
   (2026-10-25, README). After editing NUCLEO or MAPA, run `tests/test_doc_refs.py`: a result named
   by hand («Proposición 9») instead of `[Proposición 9][fd9648e7]` fails it.
7. **Run `tests/test_coq_table_drift.py`** after any table/registration edit — it catches
   `paper.md` Apéndice O and `sources/coq-verification-table.md` disagreeing.
8. **Before a large or risky Coq push** (a generalization touching many files, a
   renumbering-adjacent change), consider a checkpoint commit *first*, not only after —
   this project has explicitly asked for that ordering ("commit first since this may be a
   major change") when a multi-file attempt was about to start. Still never commit without
   asking that turn (standing rule) — this is about WHEN to ask, not a standing
   authorization to commit unprompted. If the user asks to "save this session, don't lose
   any data," that means commit AND push together, and — if also asked — a short handoff
   `.md` a fresh session could read to continue without the original context.
