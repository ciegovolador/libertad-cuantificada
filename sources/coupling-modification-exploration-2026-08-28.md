src: investigación propia (Claude Code, sesión 2026-08-28, pedido directo del usuario:
  "explore... how can we modify coupling")
title: Modificar el acoplamiento P/E — cinco variaciones rankeadas, y el ataque completo
  a la más prometedora (comparación de estabilidad Jacobiano miope vs. no-miope, caso LQ,
  con la región completa de desacuerdo, no sólo un testigo)
o/: Claude Code (sesión 2026-08-28)

# Exploration: modifying the P/E coupling (2026-08-28)

Requested directly by the user, not derived from a review or audit finding. Scope: how
the mutual-attention coupling between the two players (P, E) in the slow game of
Definición 7 (`manuscript/paper.md:2661-2689`) could be modified, what each modification
would cost/open mathematically, and which is the most promising next direction. This
document does not touch `manuscript/paper.md` and makes no claim about what should be
added there — it is exploratory, grounded in the paper's own existing statements, and
should be read as a proposal, not a result.

## 1. How coupling currently works, precisely

Each player is its own instance of Definición 1 (`paper.md:163-176`, "Es un segundo
jugador con la misma forma de la Definición 1," `paper.md:239`): a full tuple
$(p,\{e_i\},W_q,W_k,W_v,T)$. Nothing in Definición 1 or Definición 7 forces the two
players to share $T$, or any structural parameter — each free energy is

$$\mathcal{F}_P(x;\theta_P) = -\ln Z_P, \quad Z_P=\sum_j\exp(\alpha_j^P/T),\quad
\alpha_j^P=(W_q^Pp)^\top(W_k^Pe_j)$$

with **the region vectors $e_j$ read from the other player's state** — this is the
entirety of the coupling mechanism (`paper.md:2671-2672`: "La dependencia en el otro
jugador entra por el estado $x$: esa es la atención mutua, y es lo que acopla el juego
lento"). Two structural facts matter for what follows:

1. **Coupling is entirely through the fast state $x$, not the slow parameters $\theta$.**
   The slow gradient is explicitly "parcial y miope": $g_P:=\nabla_{\theta_P}\mathcal
   F_P(x;\theta_P)$ differentiates only $P$'s own energy w.r.t. $P$'s own rule, with $x$
   frozen (`paper.md:2679-2680`). The paper itself names the alternative — "derivar a
   través del equilibrio rápido — es otro modelo" — and says the difference "reaparece
   en la Proposición 6(iii)" (`paper.md:2681-2682`).
2. **Every existing stability result (Teorema 1, Lema 2, and today's closed Observación
   11 cocoercivity chain) is stated for the CURRENT coupling structure only** — general
   region count, general dimension, but always "read the other player's current-step
   state, in full, through your own myopic gradient."

## 2. Five concrete modifications

For each: what changes mechanically, whether the EXISTING Coq machinery (general-$nR$,
general-$d$ throughout `coq/theories/Satiated*.v`, `BaillonHaddadSatiatedConvergence.v`,
`KrasnoselskiiMannConvergence.v`) still applies or breaks, and what new question opens.

### (a) Partial / weighted coupling — restrict or blend which regions get read

Restrict $Z_P$'s sum to a subset $S\subsetneq\{1,\dots,R_E\}$ of $E$'s regions, or blend
$\tilde e_j:=\rho e_j+(1-\rho)\bar e$ for a fixed anchor $\bar e$ and $\rho\in[0,1]$
(full read at $\rho=1$, blind/uniform at $\rho=0$) — a limited-attention or
limited-observability reading of the other player.

**Coq impact: none.** `SatiatedDescentLemma.v`/`SatiatedCocoercivityDischarge.v` are
already stated for an abstract region count `nR` and abstract `Ccal : nat -> nat -> R`
— a restricted or blended region set is just a different instance of the same abstract
object, satisfying the same hypotheses (`hq`, `hRE`) as long as the reduced/blended set
still does. **Verdict: low novelty.** This is already inside the generality the Coq
proofs cover; it's a modeling remark (limited observability), not a new theorem.

### (b) Asymmetric coupling — $T_P\ne T_E$, or different structural access per player

**This is not actually a modification.** Nothing in Definición 1/7 forces $T_P=T_E$ or
any other shared structural parameter — each player already carries its own full tuple.
**Verdict: lowest novelty, a relabeling.** The honest framing is "the paper already
allows this and doesn't say so explicitly," not "here is a new direction."

### (c) Delayed coupling — P reads E's state from $k$ steps ago

Replace $e_j:=E_t$ with $e_j:=E_{t-k}$ (and symmetrically for E reading P), modeling
observation lag — a real feature of any actual multi-turn interaction, and the one
modification here with a direct real-world motivation (network latency, turn-taking,
asynchronous updates).

**Mechanically clean to set up**: augment the state to $\tilde x_t:=(x_t,\dots,x_{t-k})$,
which keeps the fast map first-order Markov ($\tilde x_{t+1}=\tilde F(\tilde
x_t;\theta)$) and so doesn't touch the *form* Lema 2/Teorema 1/Hecho 5 need — only the
dimension grows ($n\to n(k+1)$). **What it threatens**: delay is a classical
destabilizing mechanism in dynamical systems (delay differential equations routinely
turn a stable fixed point into a limit cycle via Hopf bifurcation as delay increases)
— and this project already has the exact machinery to detect that (`K.1 Forma normal
de Hopf`, `paper.md:2472`; K.14's cycle material). **The genuinely interesting
question**: does delayed coupling induce a Hopf bifurcation even on the **satiated
branch**, where today's `SatiatedCocoercivityDischarge.v` closure gives GLOBAL
convergence for $k=0$? If yes, that would be a striking, concrete result — "guaranteed
convergence is not robust to observation lag, even in the one regime where it's
unconditional" — with direct relevance to any real deployment with latency between
agents. **Verdict: highest novelty, moderate-to-hard tractability** — would need
re-deriving the cocoercivity-style bound for the augmented/delayed map, not a quick
port of the existing proof (the fixed point $x^*(\theta)$ and its Jacobian $D_xF$
change shape under augmentation, so `cocoercive_gradient`'s hypothesis would need to be
re-verified for $\tilde F$, not assumed to carry over).

### (d) Coupling through the slow parameters — the non-myopic alternative

Let $g_P$ depend on $\theta_E$ too, by using the **reduced** objective
$\bar{\mathcal{F}}_P(\theta):=\mathcal{F}_P(x^*(\theta);\theta_P)$ instead of the frozen
$\mathcal F_P(x;\theta_P)$ — i.e. differentiate through the fast equilibrium rather than
treating it as frozen. This is not a new definition to invent: **the paper already
computes exactly the missing term.** Proposición 6(iii) states the total derivative
carries the extra term $(\partial_{\theta_X}x^*)^\top\nabla_x\mathcal F_X$
(`paper.md:2805-2807`), and Lema 2(i) already gives $D_\theta x^*$ in closed form
(`paper.md:2731-2732`, $(I-D_xF)^{-1}D_\theta F$) — the exact ingredient needed to
assemble the reduced flow $\dot\theta=-\nabla\bar{\mathcal F}(\theta)$ (now a genuine
joint gradient system, not a pseudo-gradient) is already sitting in the paper's own
Apéndice K.

**Coq impact**: Teorema 1's Jacobian $J(\theta)$ (Lema 2(ii)) is explicitly **not
symmetric** in general (`paper.md:2740-2742`) — the reduced flow's Jacobian, built from
$\nabla^2\bar{\mathcal F}$ genuinely, would be the Hessian of a real potential (assuming
$\bar{\mathcal F}_P,\bar{\mathcal F}_E$ combine into one scalar, which they don't unless
the game is literally cooperative — for the general 2-objective case the reduced
Jacobian is still not symmetric, but it *is* built from `Lema 2`'s own already-proven
sensitivity term, so no new machinery is needed to STATE it, only to analyze its
spectrum). This directly targets the pathology Teorema 1's own remark names: "Hessianos
propios definidos positivos **no** implican estabilidad del flujo acoplado"
(`paper.md:2811-2812`) — does the non-myopic correction fix that, make it worse, or
leave it unchanged? **Verdict: most shovel-ready.** Every ingredient (the correction
term, its closed form, the existing counterexample machinery in Proposición 9/LQ) is
already in the paper; what's missing is one new theorem comparing $J$ (myopic, Teorema
1) against $J^{\text{full}}$ (non-myopic, this direction) — most naturally worked out
FIRST in the already-fully-solved LQ case (Proposición 9, K.9, K.20), where everything
is closed-form and Coq-checkable the same way `RouthHurwitzLQ.v`/`SlowRuleGameLQ.v`
already handle the myopic Jacobian's 2x2 Routh-Hurwitz analysis.

### (e) N-player generalization — more than two mutually-attending agents

Generalize (P,E) to $N$ agents, each reading regions from some subset of the others (a
reading graph, not necessarily complete). $J$ becomes an $N\times N$ block matrix; its
stability would plausibly depend on the reading graph's structure (spectral graph
theory / network-games literature, e.g. Ratliff-Burden-Sastry-style differential Nash
generalized to $N$ players, or gradient-play convergence results keyed to network
topology). **Verdict: most ambitious, least tractable near-term.** Not a small
extension — the 2-player Jacobian block structure (`paper.md:2736-2739`) generalizes
combinatorially, and NEW spectral tools (not just bigger versions of the existing 2x2
Routh-Hurwitz machinery) would likely be needed. Worth naming as a long-horizon
direction, not a next-session target.

## 3. Ranking and recommendation

| Direction | Novelty | Tractability | Grounded in existing paper material |
|---|---|---|---|
| (d) non-myopic/reduced coupling | High | **High — most shovel-ready** | Yes, almost entirely (Lema 2(i), Prop. 6(iii)) |
| (c) delayed coupling | **Highest** | Moderate — needs new cocoercivity work | Partially (state augmentation is standard, Hopf machinery exists) |
| (e) N-player | High | Low — a separate undertaking | No — genuinely new structure |
| (a) partial/weighted read | Low | Trivial | Yes, already covered by existing generality |
| (b) asymmetric $T_P\ne T_E$ | Lowest — not a real modification | N/A | Already true, undocumented |

**Recommendation: (d) first.** It is the only direction where the mathematical content
is *already derived* in the paper (Proposición 6(iii) + Lema 2(i)) and only needs
assembling into a comparison theorem — most naturally attacked first in the closed-form
LQ case (Proposición 9), where a Coq-checkable 2x2 Jacobian comparison (myopic $J$ vs.
non-myopic $J^{\text{full}}$) is realistic within the project's existing
`RouthHurwitzLQ.v`-style toolkit, before attempting the general-dimension case. **(c) is
the more exciting result if it holds** — genuinely novel, directly relevant to any real
deployment with inter-agent latency, and lands squarely on top of the satiated branch
Observación 11 just closed today (2026-08-28) — but costs more new proof work before a
first result exists, since the cocoercivity bound would need re-deriving for the
delay-augmented map rather than reused. **(e) is the honest long-horizon answer** if the
project wants to keep extending the framework past two players, but shouldn't be
started before (d) or (c) produce a first concrete result.

## 4. (d) attacked, LQ case — `coq/theories/CouplingNonMyopicLQ.v` (same day)

Verified first, by hand, that this is genuinely new content and not a re-derivation of
Proposición 9(vi): (vi) only certifies differential-Nash at $\theta^*=0$ via the
DIAGONAL Hessian entries of $\bar{\mathcal F}_P/\bar{\mathcal F}_E$ — it never assembles
the full non-myopic Jacobian $J^{\text{full}}$ or asks whether the coupled dynamics
$\dot\theta=-\bar g^{\text{full}}$ is stable, which needs the off-diagonal terms too.

**Finding**: using (vi)'s own identity $\bar{\mathcal F}_P=\tfrac12 g_P^2$,
$\bar{\mathcal F}_E=\tfrac12 g_E^2$ and (ii)'s linearity $g(\theta)=J\theta$,
$J^{\text{full}}=D\cdot J$ with $D:=\mathrm{diag}(J_{11},J_{22})$, giving the closed form
$\det J^{\text{full}}=J_{11}J_{22}\cdot\det J$ (pure `ring` identity). Since $\det J>0$
always (the myopic game is never a saddle), $\mathrm{sign}(\det J^{\text{full}})=
\mathrm{sign}(J_{11}J_{22})$ — **not** always positive. Concrete witness: at $a_0=0,
c_0=2$ — exactly Proposición 9(iv)'s own "ciclo exacto" boundary, where the MYOPIC
dynamics is a neutral center — the NON-MYOPIC dynamics has $\det J^{\text{full}}=-2<0$: a
genuine saddle, strictly unstable in one direction, at the *same* fixed point. 0
`Admitted`, `check.sh` exit 0, compiled on the second attempt (one `Rabs`-simplification
fix, one post-section-close argument-count fix — see `TODOS.md`).

**What this does NOT show**: that the non-myopic game is worse in general (only that it
can disagree qualitatively with the myopic one at the same parameter point — the sign of
$J_{11}J_{22}$ varies over the admissible region, so there are also points where both
agree).

**Extended, same day, per the user's own calibration-check follow-up ("finish what's in
motion, don't start something new")**: `detJfull_neg_iff_region` characterizes the FULL
disagreement region, not just the one witness. Within the admissible domain
($|a_0c_0|<1$), $\det J^{\text{full}}<0$ (a saddle) exactly when $a_0<-1$ or $c_0>1$ — an
open region of parameter space. This is a meaningfully stronger result than the single
boundary point: at $a_0=-2$ (admitting $c_0\in(-0.5,0.5)$), the ENTIRE admissible strip
falls in the disagreement region, and — checked directly — at $c_0<0$ within that strip
the MYOPIC dynamics is in the **convergente** regime (stable spiral/node,
$\mathrm{tr}\,J>0$), while the non-myopic dynamics is a saddle: not just "neutral cycle
becomes unstable" (the original witness) but "definitively stable becomes definitively
unstable in one direction," a full contradiction of stability verdict between the two
notions of gradient play, arising well inside the region the myopic classification calls
safe. Forward direction of the region characterization needs no admissibility hypothesis
at all (a negative product forces one factor negative); the backward direction does, to
rule out the *other* factor also flipping sign.

Next step, if pursued further: attempt the general-$m$ non-myopic comparison once/if the
project gets a linear-algebra library beyond `Coq.Reals` (the same blocker
`SlowRuleGameLQ.v`'s own header already names) — or, more immediately reachable, write up
this LQ finding as actual paper prose (a genuine addition near Proposición 9, not just a
Coq artifact) — not attempted here, needs the user's sign-off before touching
`manuscript/paper.md`.

## 5. Paper integration (2026-08-28, same day, `source-integration` skill, user said "go ahead")

**Step 1-2 (connections, placement)**: found real asymmetric coverage —
`manuscript/paper.md:3027-3034` (the "Testigo de que son independientes" paragraph, right
after Proposición 9(vi)) already stated the SOFT half of this fact ("el gradiente miope y
el reducido siguen difiriendo punto a punto... flujos distintos") without ever stating
the SHARP constructive claim underneath it (the two flows' STABILITY TYPES can outright
disagree, not just their values) — a genuine gap of exactly the kind step 1's own
"asymmetric coverage" check exists to catch. Landing site: right after Corolario 2
(`paper.md:3041-3055`, the LQ scales corollary, itself immediately after Proposición 9),
before the "Extensión" paragraph — same K.9 section, no forward-dependency issue.

**Step 3-4 (creative pass, rigor filter)**: no continuous/discrete-route question here
(this is a closed-form algebraic result, not a dynamics-evolution question) — skipped
step 3's dual-route requirement as inapplicable. Rigor check: every object used
($\bar{\mathcal F}_X=\tfrac12\bar g_X^2$, $\bar g=J\theta$ linear, $\det J>0$) is already
established by Proposición 9(ii)/(vi) and `detJ_pos` — no new hypothesis, no category
mismatch, no silent scope change. Checked for hidden consolidation (STYLE_GUIDE §XV): no
externally-imported theorem involved, not applicable.

**Step 5 (Coq)**: `./coq/check.sh theories/CouplingNonMyopicLQ.v` — exit 0, 0 `Admitted`,
9 `Qed`, verified this session before any prose was drafted (not after).

**Step 6 (integration)**: classified as **add** (new forward-pointer sentence in the
existing "Testigo" paragraph) + **add** (new "Corolario 2bis" block, own numbered slot,
right after Corolario 2 — checked first whether folding into unnumbered prose was
better to avoid numbering debt per STYLE_GUIDE §XVI's own caution; decided a numbered
slot was right here because the result has an exact, quotable `iff` characterization,
matching this paper's own convention of giving every checkable claim a precise numbered
statement, not prose). Single `bis` suffix on an isolated corollary (`Corolario 2bis`,
not part of an already-growing family) — within the skill's own stated bar for when a
suffix is fine. Caught and fixed a real STYLE_GUIDE §VIII violation in my own first draft
— had written the literal path `coq/theories/CouplingNonMyopicLQ.v` in the demonstration
text; replaced with the paper's own established `*(Verificación mecánica: §6.4.)*`
pointer convention (matched against `paper.md:2526`/`2576`/`1146` for the exact phrasing).
Updated §6.4's own theory count (`80`→`86` teorías, `19849`→`20410` líneas, recomputed
directly via `wc -l coq/theories/*.v`, not composed on the stale prior number) and added
"Corolario 2bis" to the **⊢** completo list. Added the corresponding
`sources/coq-verification-table.md` row (new row after the existing Proposición 9 row,
not folded into it — distinct claim). `tests/test_coq_table_drift.py` passes; noted for
the record that its regex tracking doesn't recognize `bis`-suffixed labels (neither this
one nor, presumably, `Observación 11bis`) — a pre-existing blind spot in the test, not
something this pass needed to fix, and not a reason to skip adding the row anyway.

**Step 8 (renumbering)**: not triggered — `Corolario 2bis` is an insertion between
existing numbers, not a renumbering of anything after it (the paper's own `bis`
convention exists specifically to avoid this cost).

## 6. (c) attacked, $k=1$ — `coq/theories/DelayedCouplingLQ.v` (same day)

User asked directly whether (a)/(b) — this document's own (c) delayed coupling and the
free-field `la estabilidad rápida` problem — are acknowledged in the paper. Checked live: `la estabilidad rápida` is, 8+
times, as the paper's own named standing open problem (`paper.md:90` etc.). Delayed
coupling is not — zero mentions of "retardo"/"rezago"/"delay" anywhere in `paper.md`.
This document is the only place it exists. User then said "try it" — attacking (c)
specifically, given its lack of pedigree made it the more genuinely uncertain of the two.

**Setup**: Proposición 9's own fast layer already reads the other player's state with an
inherent one-step lag ($x_P^{t+1}=\alpha x_E^t+\theta_P$, synchronous discrete update,
$k=0$ in the sense used here). Delaying by one MORE step
($x_P^{t+1}=\alpha x_E^{t-1}+\theta_P$) augments the homogeneous state to 4 dimensions
(a length-2 history buffer per channel).

**Finding, verified by hand and numerically before any Coq**: the resulting 4x4
homogeneous matrix $M_1$ satisfies $M_1^4=\alpha\beta\cdot I_4$ — a literal real matrix
identity (not an eigenvalue fact), matching the $k=0$ baseline's own $M_0^2=\alpha\beta
I_2$ exactly (Proposición 9(i)'s $\rho=\sqrt{|\alpha\beta|}$). Numerically confirmed via
NumPy before writing Coq: at $\alpha=0.3,\beta=-0.7$, all four eigenvalues of $M_1$ have
$|\lambda|=|\alpha\beta|^{1/4}\approx0.677$, and $M_1^4=-0.21\cdot I_4$ exactly. **Answer
to the exploration's own speculative question, for $k=1$: NO** — delay does not induce a
Hopf bifurcation or break stability in this structure. It slows convergence (the same
$\alpha\beta$ contraction factor now needs 4 steps instead of 2 to apply once,
$|\alpha\beta|^{1/4}>|\alpha\beta|^{1/2}$ for any $0<|\alpha\beta|<1$) but the SAME
admissibility threshold $|\alpha\beta|<1$ still gives convergence, with no new
hypothesis. 0 `Admitted`, `check.sh` exit 0, 4 `Qed`, compiled with one small fix
(`Un_cv`'s definition unfolds to `R_dist`, not bare `Rabs`, needed an explicit
`Rminus_0_r` rewrite to match `pow_lt_1_zero`'s conclusion shape).

**What this does NOT show**: general $k$. The pattern generalizes cleanly by the same
homogeneous-solution ansatz ($c_P\lambda^{k+1}=\alpha c_E$, $c_E\lambda^{k+1}=\beta c_P$,
giving $\lambda^{2(k+1)}=\alpha\beta$ for every root) — verified numerically for
$k=0,1,2,3$ (period $2(k+1)$ each time, spectral radius $|\alpha\beta|^{1/(2(k+1))}$,
monotonically increasing toward 1 as $k\to\infty$ but never reaching it for any finite
$k$, given $|\alpha\beta|<1$) — but NOT mechanized here: would need an indexed
length-$(k+1)$ history buffer type and an induction on $k$, meaningfully more
infrastructure than this file's fixed 4-dimensional record. Also does not address the
general satiated-branch (non-LQ) case at all — re-deriving cocoercivity for a
delay-augmented map remains the separate, harder undertaking §2(c) above already named.

**Not yet integrated into the paper.** Unlike (d) (`Corolario 2bis`), this hasn't been
run through `source-integration` — it's a genuine finding but the general-$k$ picture is
incomplete, and integrating a $k=1$-only result into the paper's own general-parameter
style would need either finishing the general-$k$ Coq work first or being explicit in
the prose that only $k=1$ is proved. Flagged, not executed — needs the user's call on
whether $k=1$-only is worth writing up now or whether general $k$ should come first.

## 7. (c) attacked on the SATIATED branch, $k=1$ — `coq/theories/SatiatedDelayedCouplingLQ.v` (same day)

The roadmap question §2(c) asked was specifically about the satiated branch: at $k=0$ the
satiated update converges *globally*, unconditionally (Observación 11) — does a $k$-step
delayed read break that, possibly via a Hopf bifurcation? §6 did not answer it (its own
scope note says it covers the crossing closure only). This file does, at the LQ level.

**Setup, faithful to Definición 1.** The fast layer is $p_{t+1}=p_t+\eta b_t$
($\eta>0$), and on the satiated branch $b=-\nabla\phi$. In the one-region LQ closure the
potential is quadratic in the gap to the other player's state $e$, so $\nabla\phi=(1/\eta)\rho(p-e)$
with $\rho:=\eta\cdot$slope (the dimensionless step/coupling), giving:

- $k=0$: $p'=(1-\rho)p+\rho e$, $e'=(1-\rho)e+\rho p$. Difference channel
  $d:=p-e$: $d'=(1-2\rho)d$ — stable iff $|1-2\rho|<1$ iff $0<\rho<1$ `k0_stable_iff`.
- $k=1$ (one extra step of read lag): $p'=(1-\rho)p+\rho e_{-1}$ and symmetrically.
  Difference channel: $d_{t+1}=(1-\rho)d_t-\rho d_{t-1}$, characteristic polynomial
  $\lambda^2-(1-\rho)\lambda+\rho$ of the companion $[[1-\rho,\,-\rho],[1,0]]$
  (two-line trace/determinant check `companion_pairs`).

**Finding, verified by hand and numerically (k=1,2,3) before any Coq.** Schur-Cohn
stability of the $k=1$ channel — stated, exactly as the whole WASM track does
(`BivectorDiscreteSchurCohn.v`'s convention), as real coefficient inequalities
$|\rho|<1\ \wedge\ |1-\rho|<1+\rho$ on the (trace, determinant) $=(1-\rho,\rho)$ pair,
with no eigenvalue-existence import — is equivalent to $0<\rho<1$ `k1_stable_iff`. That
is the **same** admissible region as $k=0$ `satiated_delay_preserves_admissible_region`,
`satiated_delay_threshold`/`_k1`. **Answer: on the satiated branch, $k=1$ delay does NOT
shrink the admissible step** — the linear closure shows no delay-induced instability
anywhere inside the region where the undelayed map is comfortable.

**What delay does change: the type of the marginal mode at the shared boundary
$\rho=1$** `satiated_delay_boundary`. At $\rho=1$:

- $k=0$: eigenvalue $-1$ (real; the map is marginal at period 2) `k0_marginal_at_one`.
- $k=1$: characteristic polynomial $\lambda^2+1$, discriminant $-4<0$; the roots are the
  complex-conjugate pair $(0,\pm1)$, both solving the quadratic and both lying ON the
  unit circle (square modulus $1$) `lambda2_one_pair_on_unit_circle`. That is the linear
  Neimark–Sacker / discrete-Hopf signature the exploration named — appearing **at the
  same $\rho=1$** as the $k=0$ crossing, not earlier.

So the honest linear summary: delay turns the boundary oscillation from a real 2-cycle
into a 4-cycle (complex pair), the rotational signature of an incipient Hopf — but it
does not move the boundary. The nonlinear cocoercivity re-derivation for the
delay-augmented map (which would decide whether a genuine cycle exists for $\rho$ just
past 1) remains the open, harder undertaking §2(c) named — not attempted here. **Update,
same day: §10 below resolves the k=1 difference-channel half of exactly that undertaking
with a discrete Lyapunov certificate — the augmented map turns out not to be a gradient
map, so the correct replacement of the cocoercivity/descent story, not cocoercivity
itself.**

**Neutral "course" mode survives the delay**: the all-equal mode is a fixed point at
$k=1$ (`k1_constant_history_fixed`) exactly as the sum $p+e$ is invariant at $k=0$
(`k0_sum_preserved`) — the known conserved direction persists under the delayed read.

**Honest scope.** (i) $k=1$ mechanized; general $k$ checked numerically
($\lambda^{k+1}-(1-\rho)\lambda^k+\rho$, threshold $\rho<1$, marginal roots on the unit
circle at $\rho=1$) but not mechanized — an indexed history buffer is the same barrier
as in §6. (ii) Linear/LQ level only; Schur conditions as the working definition of
stability, matching the whole WASM track. (iii) The nonlinear satiated branch (non-LQ)
is untouched, as §6 already flagged. 0 `Admitted`, `check.sh` exit 0, 16 `Qed`.

**Not yet integrated into the paper** — same status as §6: exploratory research, needs
the user's call (and presumably general-$k$ + the nonlinear half) before it earns prose.

## 8. "Simplify by generalizing" — §6's general-$k$ gap closed, for the pure-crossing family — `coq/theories/GeneralPureDelayGeneration.v` (same day)

User redirected mid-session ("defer mechanic work, focus on conceptual" — after a web-lab
build was started — then "keep exploring open question, try to simplify by generalizing
even more"), pointing at this project's own named pattern (`PsdRepeller.v`'s
`open_ball_repeller`, "simplify by generalising") rather than at literal implementation
work.

**The realization**: §6's own honest-scope note said general-$k$ needed "an indexed
length-$(k+1)$ history buffer type and induction on $k$, real additional infrastructure."
That's true if you insist on representing the augmented STATE explicitly (a length-$(k+1)$
vector). It's not true if you work directly with the ORIGINAL sequence and sample it at
the right rate. For a pure delay recursion $x_{s+1}=b\cdot x_{s-m}$ (no self-term — exactly
§6's crossing channel, $x_P^{t+1}=\alpha x_E^{t-k}$, reduces to this shape with an
appropriate reindexing), the $(m+1)$-step-apart subsequence $n\mapsto x_{n(m+1)+r}$
satisfies the TRIVIAL recursion $x_{n(m+1)+r}=b\cdot x_{(n-1)(m+1)+r}$ — a plain scalar
geometric sequence, $b^n\cdot x_r$, provable by induction on the GENERATION count $n$
alone. $m$ never appears in the induction — one proof covers every delay length.

**Verified numerically first** (3 random trials, random $m\in\{0,\ldots,4\}$, random real
$b$, random starting residue $r$) before writing Coq — all matched to $10^{-9}$.
`pure_delay_generation`: $x(n(m+1)+r)=b^n\cdot x(r)$, general $m$. `pure_delay_generation
_to_zero`: $|b|<1$ gives decay to $0$ for every $m$, proved once instead of case-by-case
for $m=0,1,2,\ldots$ as §6 left it. Recovers `DelayedCouplingLQ.v`'s own $k=1$ result
(`Mstep1_fourth_eq`, $M_1^4=\alpha\beta\cdot I$) as the $m=1$ instance of one general fact,
rather than a separately-proved special case. 0 `Admitted`, `check.sh` exit 0, 2 `Qed`,
compiled with three small fixes (a base-case tactic mismatch — treated an algebraic goal
as an index-equality one; a wrong `Rabs_pos`/disjunction pattern where `Rabs_pos_lt` was
the actual lemma needed for `x≠0 → Rabs x > 0`; a stray `Rminus_0_r` rewrite targeting a
hypothesis that was never `Un_cv`-shaped to begin with).

**What this does NOT close.** Checked by hand before claiming otherwise:
`SatiatedDelayedCouplingLQ.v`'s own recursion, $d_{t+1}=(1-\rho)d_t-\rho d_{t-1}$, has a
nonzero SELF-term $(1-\rho)d_t$ — it is not an instance of the pure-delay shape this file
proves. The "one clean induction, no buffer" trick relies on the recursion depending
*only* on the delayed term; a self-term breaks the "each generation is one scalar
multiply" structure directly. That file's own general-$k$ gap (verified numerically for
$k=0,1,2,3$ there, not mechanized) needs a genuinely different argument and remains open —
this pass does not touch it, and neither result subsumes the other. **Update, same day: §9
below supplies exactly that "genuinely different argument" (a Cauchy-Schwarz + equality
forcing on the amplitude) and closes the satiated branch's general-$k$ gap.**

## 9. §7's own general-$k$ gap closed — `coq/theories/SatiatedDelayedGeneralK.v` (same day)

Backing up one number (as its predecessor §8 backed up one number in the other direction):
the recursion $d_{t+1}=(1-\rho)d_t-\rho d_{t-k}$ now has its general-$k$ certificate
mechanized, using the genuinely different argument §8 verified by hand was needed (a
nonzero self-term $(1-\rho)d_t$ breaks the sampling trick). Setup verbatim: one complex
root $l$ of the characteristic polynomial $\lambda^{k+1}-(1-\rho)\lambda^k+\rho$, $k\ge1$,
$0<\rho$; the amplitude $t:=|l|$, with the whole proof carried out on the real pair
$(t,\rho)$ in $\mathbb{R}^2$ (`Cplx := (R*R)%type`) under the same dependency-free
`Reals+Lra` infrastructure as the whole LQ track.

**Modulus sandwich.** Rewriting the equation as a modulus identity gives the real
sandwich $t^{k+1}\le(1-\rho)t^k+\rho$ (`cabs2_delayed_expand` + Cauchy-Schwarz +
`Rsqr_le_abs_0` — the equality form with the mixed term $2(1-\rho)\langle w,-1\rangle$,
$w:=l^k$) on one side and $t^{k+1}\ge(1-\rho)t^k+\rho$ when $t\ge1$ (`tri_poly_bound`) on
the other. The equation thus forces equality, and equality forces $t=1$
(`tri_poly_eq_forces`, an `lra`-terminated root on the polynomial in $t$). The boundary
behaviour is the same chain read once: at $\rho=1$ the equation $l^{k+1}=-1$ forces
$|l|=1$ by a direct `Rabs`/`Rsqr` argument (`satiated_delay_general_k_boundary_roots_unit`)
— marginal roots stay ON the unit circle at the same $\rho=1$, matching §7's $k=1$
finding; no delay moves the boundary, at any $k$.

**The key structural decision.** $t=1$ is a *real* possibility of the sandwich — the
modulus chain alone cannot contradict it (`lra` finds no contradiction). The strict
"inside" claim therefore has to come from complex arithmetic: at $|l|=1$ the unfolded
modulus identity becomes $1=(1-\rho)^2+\rho^2+2(1-\rho)\langle w,-1\rangle$, and
Cauchy-Schwarz forces $\langle w,-1\rangle=\rho$, i.e. $fst(w)=-1$; with $snd(w)^2=0$
via `Rsqr_eq_0` this gives $w=l^k=-1$; back-substituting into the equation then yields
$l\cdot(-1)=-1$, i.e. $l=1$, i.e. $w=1$ — the contradiction $-1=1$. Hence
`satiated_delay_general_k_root_inside`: every root lies strictly inside the unit disk for
$0<\rho<1$. **Answer, all $k$: no Hopf crossing on the satiated branch** — the boundary
oscillation is always the complex rotational signature ON $\rho=1$, exactly §7's verdict.

**Honest scope.** Same convention as the whole line: linear/LQ level, Schur-style real
inequalities as the operative definition of stability, no eigenvalue-existence import.
Powers of the amplitude are added to the shared lemmas (`pow_one`,
`t_ge_1_pow_ge`, `pow_le_base`, `pow_lt_one`, `pow_eq_1_nonneg` — nothing new in the
paper's own scope). 0 `Admitted`, `./coq/check.sh` code 0, 28 `Lemma` + 2 `Theorem`
(30 `Qed`). Registered at `_CoqProject`/`TEST_SUMMARY.md`/`README.md`/`TODOS.md` on the day.

**K.1 verdict, recorded here.** The result also answers (negatively) the question 10th-pass
only asked about the *pure-crossing* route: does the LQ map's own cubic term give a
shortcut to K.1's still-open "exact Hopf coefficient" question? No — the cubic term of the
LQ map is identically zero, so the certificate has no algebra to offer there. Its genuine
yield is (a) the boundary certificate just proved (roots of $\lambda^{k+1}+1$ on the unit
circle) and (b) the sharpened continuous target implicit in the sandwich: the same
argument structure carries over to the log-sum-exp third derivative at the fixed point.
Neither is integrated into the paper.

## 10. The nonlinear half of (c): a Lyapunov certificate, not cocoercivity — `coq/theories/SatiatedDelayLyapunovK1.v` (same day)

Roadmap §5's own named-open blocker for (c): "la cocoercividad habría que re-derivarla
para el mapa aumentado". Executed via the project's `attack-coq-gap` process (derive by
hand FIRST, then mechanize). The by-hand derivation reframes the task: the
delay-augmented update $(d_t,d_{t-1})\mapsto(d_{t+1},d_t)$ has Jacobian
$[[1-\rho,-\rho],[1,0]]$, symmetric **only if** $\rho=-1$ — for $0<\rho$ it is not a
gradient map, so the cocoercivity notion itself (gradient-flavoured) does not transfer.
The correct analogue is a discrete Lyapunov certificate $V_t$ with an exact per-step
decrement, in the analytic style of Observación 11's descent lemma. For $k=1$ a closed
form fits (2-dimensional state):

$$V(a,b):=(1+\rho)a^2+(1+\rho)\rho^2b^2-2\rho(1-\rho)\,ab$$

— $(1+\rho)$ times the clean form $a^2+\rho^2b^2-\frac{2\rho(1-\rho)}{1+\rho}ab$,
rescaled to a division-free polynomial so the proof runs in the WASM bundle (which
cannot load the `ring` plugin; the first `field`-based attempt hit
`ring_plugin.cma` missing). Exact decrement
(`delay_map_lyapunov_decrement`): $V(d_{t+1},d_t)=V(d_t,d_{t-1})-4\rho(1-\rho)d_t^2$.
The coefficient $4\rho(1-\rho)>0$ for $0<\rho<1$, so energy strictly decays per step
(`delay_map_lyapunov_decreasing`); telescoping gives $\sum_t d_t^2<\infty$ and
$d_t\to0$ (by-hand corollary, same structure as §7's Schur/Cohn verdict but now a
*constructive descent* rather than a root-location claim). At $\rho=1$ the coefficient
vanishes and $V=(1+\rho)(d_t^2+d_{t-1}^2)$ is **exactly conserved**
(`delay_map_lyapunov_conserved_rho_eq_one`) — the marginal 4-cycle reappears as a
conservation law, matching `lambda2_one_pair_on_unit_circle`. So the honest answer to
the roadmap's "re-derive the cocoercivity bound": the augmented map forfeits the
gradient structure that cocoercivity needs, and the descent certificate is the
operational replacement — for $k=1$ in closed form, mechanically verified.

**Same-day two-step half (verified in scratch, then merged into the file).** Two pieces
turn the by-hand corollaries into computed identities. (1) The energy budget is now an
exact telescoping *equality*
(`delay_map_lyapunov_energy_telescoping`, induction over `sum_f_R0` with `tech5`):
$$4\rho(1-\rho)\sum_{t=0}^{N} d_{t+1}^2 = V(d_1,d_0)-V(d_{N+2},d_{N+1}),$$
so the monitored bound $\sum d_t^2\le V_0/(4\rho(1-\rho))$ reduces the whole hand-side
remainder to the definiteness bound $V>0$ on the terminal term — which the closing half
below mechanizes.
(2) A uniform two-step contraction (`delay_map_lyapunov_two_step_contraction`)
$$V(d_{t+2},d_{t+1})\le\bigl(1-2\rho^4(1-\rho)\bigr)V(d_t,d_{t-1}),\qquad d_{t+2}=(1-\rho)d_{t+1}-\rho d_t,$$
built from exact-square identities $a^2+\mathrm{map}(a,b)^2\ge\rho^3(a^2+b^2)$
(`two_variable_form_pow3_lower`, difference is $(1-\rho)(1+\rho^2)a^2+(1-\rho)(a-\rho b)^2$)
and $V\le2(a^2+b^2)$ (`lyapunov_state_upper`, via
$2(a^2+b^2)-V=(1-\rho)(a+\rho b)^2+2(1-\rho^2)b^2$), all proven as squares +
`Rmult_le_pos` so nothing leaves the WASM-safe `nra`/`lra` world. This rate is
**not** a per-step geometric rate: the one-step decrement only sees $d_t^2$, not $V_t$
($V_t$ is incomparable to $c\cdot d_t^2$ alone — the cross term $2\rho(1-\rho)ab$);
the contraction is uniform over pairs of steps, with rate $2\rho^4(1-\rho)$.

**Closing half, same day (verified native + WASM, then merged into the file, 13→18 `Qed`).**
Five pieces close the last hand-side step of the budget chain and iterate the rate.
(1) `lyapunov_state_lower_excess` — the division-free square identity
$$(1+\rho)V(a,b)=\bigl((1+\rho)a-\rho(1-\rho)b\bigr)^2+4\rho^3 b^2;$$
(2) `lyapunov_state_lower_nonneg` — $V\ge0$ for $0<\rho$ (via `Rmult_le_reg_l` applied to
$1+\rho>0$, no division; the corollary needs only $\rho>0$, not $\rho<1$; the coefficient
$4\rho^3\ge0$ is a product of nonneg factors); (3) with the telescoping equality (1) of the
previous half, `delay_map_lyapunov_energy_budget` — the finite-horizon budget as a theorem,
in multiplied (division-free) form
$$4\rho(1-\rho)\sum_{t=0}^{N}d_{t+1}^2\le V(d_1,d_0),$$
so the whole finite-horizon chain is now mechanized (only the infinite-limit corollary
$d_t\to0$ — series-convergence $\Rightarrow$ term $\to0$ — stays imported by convention).
(4) `delay_map_lyapunov_theta_nonneg` — $0\le\theta$ for the rate
$\theta:=1-2\rho^4(1-\rho)$: the chain $\rho^4\le\rho$ (from $\rho\in(0,1)$), the
$(2\rho-1)^2$ square giving $4\rho(1-\rho)\le1$, and the monotone scaling
$2\rho^4(1-\rho)\le4\rho(1-\rho)$, all $nra$-composed, no division. (5)
`delay_map_two_step_iter` (a `Fixpoint` on the pair state $R\times R$ — n applications of
the two-step push, so no nat arithmetic and no `lia` enter) plus
`delay_map_lyapunov_two_step_iterate` — the geometric bound on even-time states
$$V(\text{state after }2n\text{ steps})\le\bigl(1-2\rho^4(1-\rho)\bigr)^n V(a,b),$$
an induction using the contraction lemma + `Rmult_le_compat_l` (needs $\theta\ge0$, hence
(4)) + `tech_pow_Rmult`. Everything stays in the `nra`/`lra` world.

**Honest scope.** (i) $k=1$ mechanized (the closed-form $V$ is 2-dimensional); the
general-$k$ root-location is in `SatiatedDelayedGeneralK.v`, but the closed-form
Lyapunov for general $k$ stays open (higher-dimensional companion structure); (i-bis)
the $V>0$/definiteness bound is now mechanized (`lyapunov_state_lower_nonneg` above);
the only remaining hand-side step of this line is the *pointwise limit* $d_t\to0$
(infinite-series convergence), imported per project convention. (ii) The whole $(c)$-line remains at the one-region
LQ-analytic level of the difference channel; the potential-level nonlinear
re-derivation is still not done. (iii) Now integrated into the paper (19th pass, explicit user call — §12's caution, which
jumped the gun, is obsoleted and rewritten below): one sentence in the K.13 delay
paragraph (decrement, $V\ge0$, finite budget, two-step geometric rate; the general-$k$
closed form declared open there) plus the §6.4 ◐ note and its refreshed aggregate count.
Same (LQ one-channel) scope kept. 0 `Admitted`, `./coq/check.sh` code 0, 18 `Qed`;
one design-redo (the division-free rescale) and the usual $nra$/product-decomposition
discipline (the conceptual blocker found along the way: plain `nra` cannot close the
raw quadratic claims — both bounds needed their exact-square identities first);
registered at `_CoqProject`/`TEST_SUMMARY.md`/`README.md`/`TODOS.md`.

## 11. Paper integration of §7/§9's result, `source-integration` complete (same day)

(Renumbered from a colliding "§10" — two concurrent sessions on this same repo each
picked "10" for their next section; §10 above is the one §8's own forward-reference
("§10 below resolves...") expects, so this section moved down and got the next free
number instead, to keep both the file's own numbering sequential and that citation
correct. No content changed, only the position and the number.)

User: "follow the process, check implication, verify source and after that integrate."
With §9 closing general-$k$, the satiated-branch delay result stopped being a $k=1$-only
numeric case and became the closed-form, general-parameter shape the paper's own style
expects — the reason it was held back from integration in §7 no longer applies.

**Step 1 (connections)**: direct extension of `Observación 11` itself (not `Observación
11bis`, which is a different axis — perturbing $V$, not delaying observation). Checked
`Observación 11bis`'s own scope (`paper.md:3341-3383`) to confirm no overlap before
placing this separately.

**Step 2 (placement)**: as an unnumbered paragraph immediately after `Observación 11`'s
own demonstración (`paper.md:3294-3339`), before `Observación 11bis` — same section
(Apéndice K.13), no numbering debt (already two `bis`/`ter`-adjacent extensions on
Observación 11 would start the "growing family" STYLE_GUIDE §XVI warns about; an
unnumbered paragraph avoids the question).

**Step 4 (rigor)**: explicitly scoped in the paper text itself as "reducción LQ de un
canal, no la Observación 11 general en $R,d$ cualesquiera" — the honest-scope note is
part of the integrated sentence, not left implicit.

**Step 5 (Coq)**: both `SatiatedDelayedCouplingLQ.v` ($k=1$) and
`SatiatedDelayedGeneralK.v` (general $k$) recompiled this session directly (not trusted
from the source's own table) — exit 0 both, 4+30 `Qed`, 0 `Admitted`.

**Step 6 (integration)**: **add** — new unnumbered paragraph, cited from `Observación
11`'s own `◐` entry in `sources/coq-verification-table.md` and §6.4's parcial list.

**§9's K.1 finding — deliberately NOT integrated.** It's a negative/exploratory result
(the LQ toy model's cubic term is trivially zero, so it doesn't shortcut K.1) with no
positive claim to state yet — correctly left as a recorded finding here, not paper prose.
Flagging it as still worth a future look if the sharpened continuous target (§9's
log-sum-exp third-derivative connection) is ever pursued past the LQ case.

**Updated**: `sources/coq-verification-table.md` (extended `Observación 11`'s own row
with a new "Continuación" paragraph, not a separate row — same object), §6.4 (theory
count recomputed fresh — 91 teorías, 21558 líneas — and a mention added to Observación
11's own `◐` entry). `tests/test_coq_table_drift.py` passes.

## 12. `SatiatedDelayLyapunovK1.v`'s certificate — integration deferred, then resolved (19th pass)

Checked whether §10's Lyapunov certificate should go into the paper alongside §11's own
integration of the same neighborhood (`Observación 11`'s delay paragraph) — decided NOT
to, that pass. Reason: §11's integrated sentence already states the headline result
("no Hopf crossing, any $k$, same threshold") in general-$k$ form via
`SatiatedDelayedGeneralK.v`; §10's Lyapunov certificate is $k=1$-only and answers a
*different* question (a constructive decay certificate/rate, not just root-location) —
worth its own sentence eventually, but adding it then would mean either scope-narrowing
the paragraph that was just written in general-$k$ form back down to $k=1$, or running
two certificates side by side for the same fact, neither of which source-integration's
own rigor filter (step 4) should wave through without the user's explicit call on which
is worth the paper's attention. Left as a flagged, ready candidate — verified in Coq,
not yet placed.

**Resolved 2026-08-28 (19th pass, explicit user call — "1,2 log all this go for it").** The
certificate is now integrated. Crucially, the §12 worry did not materialize: the
general-$k$ headline was *not* scope-narrowed. The K.13 delay paragraph keeps its
general-$k$ sentence untouched and gains the certificate beside it as the **k=1
quantitative companion** — exact decrement, definiteness $V\ge0$, finite budget
$4\rho(1-\rho)\sum_{t\le N}d_{t+1}^2\le V(d_1,d_0)$, uniform two-step contraction with
geometric rate $\theta=1-2\rho^4(1-\rho)$ — with "closed form is $k=1$; general-$k$ open"
declared in its own parenthetical. §6.4's ◐ note carries the same content (18 `Qed`, 0
`Admitted`) and its aggregate count was refreshed (21916→22070) in the same pass. Scope
stays doubly honest: LQ one-channel only; general-$k$ closed form still open.

## 13. Combining §9's general-$k$ delay result with Observación 11bis's $V$-neighborhood — bounded-$\rho$ bridge, closed (same day)

Attacked via `attack-coq-gap`, following a calibration-check recommendation: does §9's
general-$k$ delay-robustness (`SatiatedDelayedGeneralK.v`, no Hopf crossing for any
$k\ge1$ when $0<\rho<1$) survive on the open neighborhood of $V$ that Observación 11bis
already grants, not just the exact tied-satiated line?

**Hand-derivation first.** Read both targets before writing Coq. Observación 11bis's own
mechanism (`manuscript/paper.md`) is general in $R,d$: a matrix coercivity margin $r_0$ on
the symmetric part of $D_pb$, general vector perturbation $\Delta$. §9's delay result
(`SatiatedDelayedGeneralK.v`) lives entirely inside the *scalar* one-channel LQ reduction
already flagged by its own honest-scope sentence — $\rho$ is a single real number ("$\eta$
times the local slope of the potential"), not a matrix. These are not directly composable:
extending 11bis's own general-$R,d$ mechanism to cover the delay recursion would need
re-deriving the delay char-poly analysis in vector form (a real, open lift, not attempted).

But checking `satiated_delay_general_k_root_inside`'s actual signature
(`coq/theories/SatiatedDelayedGeneralK.v:504`) showed it is *already* stated for
**arbitrary** `rho : R` with hypotheses `0 < rho`, `rho < 1` — not tied to one specific
value coming from the exact tied-satiated line. That means any $V$-perturbation of this
*same* one-channel LQ reduction whose local $\rho$ stays inside an explicit margin of
$(0,1)$ is automatically covered by the existing theorem, no new spectral argument
needed — exactly 11bis's own bounded-$\Delta$ mechanism, transplanted onto this file's
scalar $\rho$ instead of 11bis's general Jacobian.

**Mechanized.** `rho_perturbed_in_open_interval` (elementary real inequality,
`Rabs_def2`+`lra`) plus `satiated_delay_general_k_root_inside_perturbed` (direct corollary
chaining it into the existing theorem), appended to `SatiatedDelayedGeneralK.v` itself (no
new file — avoids the `Cplx`/`Cplus`/... name collision with `RouthHurwitzLQ.v` that a
separate importing file would hit, same collision this project has hit before). Iterated
in `ZZZRhoNeighborhood.v` first (one real bug: `apply rho_perturbed_in_open_interval;
assumption` left `margin` an unresolved metavariable since it doesn't appear in the
lemma's conclusion — fixed by supplying it explicitly,
`apply (rho_perturbed_in_open_interval rho delta margin)`), then ported in. 0 `Admitted`,
`check.sh` exit 0, +2 `Qed` (30→32 in that file).

**Paper integration.** Classified **integrate**, not a new numbered result: one sentence
folded into the existing unnumbered delay paragraph
(`manuscript/paper.md`, right before its own `(Alcance: ...)` scope sentence, which needed
no change — still accurate). §6.4's theory-count aggregate was also found stale while
here (91→92 files, a drift unrelated to this specific change — some files landed
untracked earlier without the count being refreshed) and corrected to a fresh count
(93 teorías, 22282 líneas) rather than composed on the old number, per this project's own
§6.4 convention — refreshed in the 19th pass (21916→22070, the k=1 closing-pass growth), then
again in the 20th pass (22070→22282, the k=2 closing-pass growth via `SatiatedDelayLyapunovK2.v`).

**Alcance, dicho sin rodeos**: this is a real but modest bridge — it does NOT extend
Observación 11bis itself to cover the delay channel, and it does NOT lift the delay
result to general $R,d$. Both individual results keep their own honest scope untouched;
this closes the specific narrow overlap where they share a mechanism (bounded
perturbation preserving a stability margin) inside the one-channel LQ reduction the delay
result already lives in. The genuinely open, harder version — delay-robustness in general
$R,d$ vector form, matching 11bis's own generality — remains unattempted.

## 14. The k=2 closed-form Lyapunov instance — `SatiatedDelayLyapunovK2.v` (20ª pass, same day)

**The first machine-checked instance of the general-$k$ closed-form Lyapunov certificate beyond $k=1$.** Extends §10's $k=1$ result (2 state variables) to $k=2$ (3 state variables): the retarded map $d_{t+1}=(1-\rho)d_t-\rho d_{t-2}$ admits the closed-form certificate $V_2(a,b,c):=(1+2\rho)a^2+(1+2\rho)\rho^2b^2+(1+2\rho)\rho^2c^2+2\rho(2\rho-1)ab-2\rho ac+2\rho^2bc$ with **exact per-step decrement** `delay_map_lyapunov_decrement2`: $V_2(d_{t+1},d_t,d_{t-1})=V_2(d_t,d_{t-1},d_{t-2})-4\rho(1-\rho)d_t^2$ (`nra`, no `ring`/`field` — WASM restriction), and **exact conservation at $\rho=1$** `delay_map_lyapunov_conserved2_rho_eq_one` (the $k=1$ marginal 4-cycle generalized to 3 variables). Definiteness $V_2\ge0$ via division-free square-excess `lyapunov_two_lower_excess` ($(1+2\rho)V_2=\mathrm{sq}^2+2\rho^3(2b+c)^2+4\rho^3(2\rho+1)c^2$) with corollary `lyapunov_two_lower_nonneg` ($V_2\ge0$ via `Rmult_le_reg_l`, only $\rho>0$). Exact telescoping `delay_map_lyapunov_energy_telescoping2`: $4\rho(1-\rho)\sum_{t=0}^N d_{t+2}^2=V_2(d_2,d_1,d_0)-V_2(d_{N+3},d_{N+2},d_{N+1})$ (identity, via `tech5`+`sum_f_R0`), and finite budget `delay_map_lyapunov_energy_budget2`. 7 `Lemma`, 0 `Admitted`, `./coq/check.sh` exit 0, 212 lines.

**Scope, stated honestly**: (i) $k=2$ mechanized — the FIRST instance beyond $k=1$; the general-$k$ pattern (verified by hand / symbolically for $k\le15$: $V_k(x_0..x_k)=(1+k\rho)x_0^2+(1+k\rho)\rho^2\sum x_i^2+\rho\sum_v((k-2(v-1))\rho-1)x_0x_v+\rho^2\sum_{u<v}((k-2(v-u))\rho+1)x_ux_v$, with the same decrement $V_k(d_{t+1},..)-V_k(d_t,..)=-4\rho(1-\rho)d_t^2$) is DERIVED by hand but its inductive Coq declaration (induction over dimension) is NOT attempted here; (ii) one-channel LQ level, same as §10; (iii) **not integrated into the paper yet** — same exploratory status as `SatiatedDelayedGeneralK.v` / `SatiatedDelayedCouplingLQ.v`; the integration into the 'Retardo en la observación' paragraph (K.13) and the §6.4 (◐) note is pending the user's call, exactly as §10's K1 was until the 19th pass. The §6.4 aggregate is refreshed by this file: 22070→22282 lines, 92→93 theories (0 `Admitted` in both blocks).
