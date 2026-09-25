src: síntesis
title: Sequence layers as optimizers — delta rule, gating, preconditioning, and connections to the libertad project
o/: user-provided formal mapping with verified DOIs + project analysis

# Sequence layers as optimizers

Formal equivalence between recurrent sequence-model layers and optimization
algorithms, tracing the progression from simple delta rule to fully decoupled
gated preconditioned updates. Followed by analysis of relevance to the
libertad project: 2nd/3rd order effects, equivalences, missing links, and
Coq formalization.

Review/verification history, corrections, and connection-hunting log:
`sources/delta-rule-review-log.md`.

---

## 1. Standard Delta Rule (SGD in the forward pass)

Instead of purely accumulating key-value pairs, the model minimizes a local
regression loss $L = \frac12 \| S_{t-1} k_t - v_t \|^2$ via a single step of
gradient descent:

$$S_t = S_{t-1} + \beta_t (v_t - S_{t-1} k_t) k_t^\top$$

- $S_t$: memory state (fast weights) matrix
- $v_t$: target value vector to be written
- $S_{t-1} k_t$: memory's *current prediction* for the key
- $\beta_t$: scalar learning rate

**Derivation check** (ruthless rigor):
$\nabla_S L = (S_{t-1} k_t - v_t) k_t^\top$ (derivative w.r.t. $S$ at $S_{t-1}$).
SGD: $S_t = S_{t-1} - \beta_t \nabla_S L = S_{t-1} + \beta_t (v_t - S_{t-1} k_t) k_t^\top$ ✓.

## 2. Gated DeltaNet (adding weight decay)

Introduces a data-dependent decay gate $\alpha_t \in (0,1)$ to allow global
forgetting. In optimization terms this is mathematically identical to adding
weight decay to the SGD step:

$$S_t = \alpha_t S_{t-1} + \beta_t (v_t - S_{t-1} k_t) k_t^\top$$

**Derivation**: $S_t = \alpha S_{t-1} + \beta (v - Sk)k^\top
= S_{t-1} - (1-\alpha) S_{t-1} + \beta (v - Sk)k^\top$.
The term $-(1-\alpha)S_{t-1}$ pushes $S$ toward zero = weight decay toward
origin, strength $(1-\alpha) \in (0,1)$. At $\alpha=1$ the decay vanishes and
the standard delta rule is recovered.

Introduced in earlier Mamba / DeltaNet hybrid architectures leading up to the
2025–2026 boom.

## 3. Online Scaled DeltaNet (OSDN)

Replaces the scalar learning rate $\beta_t$ with an online diagonal
preconditioner $D_t = \operatorname{diag}(d_t)$ learned dynamically via
hypergradient feedback. It right-preconditions the update, providing a
second-order (AdaGrad-like) optimization step to handle features with varying
curvature:

$$S_t = \alpha_t S_{t-1} + (v_t - S_{t-1} k_t) (D_t k_t)^\top$$

$D_t \in \mathbb{R}^{d_k \times d_k}$ diagonal, so $(D_t k_t)_j = d_j k_{t,j}$
— a per-feature learning rate. In 1D, $D_t$ collapses to scalar $d_t$ and
OSDN coincides with the gated delta rule (with $\beta_t = d_t$); the novelty
is the hypergradient meta-update for $d_t$, not the forward-pass form.

**Correction (review log §12.A1), confirmed against the source directly (§17,
session continued)**: $D_t$ is not a generic curvature preconditioner — it is an
*online estimate of the fluctuation-dissipation susceptibility block* that
`fluctuation-dissipation-linear-response.md` (line 30) derives for the project's own
softmax layer: $\partial w/\partial\alpha = (1/T)(\operatorname{diag}(w)-ww^\top) =
\operatorname{Cov}_w(V,C)$ — checked verbatim against the source file, formula
matches exactly. Precisely: OSDN's diagonal $D_t$ approximates
$\operatorname{diag}(w)\odot(1-w)$, the per-key **variance** term $w_i(1-w_i)$ on the
diagonal of that covariance — not the full Fisher/covariance matrix, since it drops
the off-diagonal $-w_iw_j$ cross terms entirely (not just "restricted to the
diagonal" loosely — this is the exact matrix identity being approximated).

DOI: [10.48550/arXiv.2605.13473](https://doi.org/10.48550/arXiv.2605.13473)
(OSDN: Improving Delta Rule with Provable Online Preconditioning in Linear
Attention)

## 4. Gated DeltaNet-2 (Kimi Delta Attention / KDA)

Tying the write step and erase step to a single scalar restricts the model.
Gated DeltaNet-2 decouples them by introducing a channel-wise erase gate
$b_t \in [0,1]^{d_k}$ on the key axis and a channel-wise write gate
$w_t \in [0,1]^{d_v}$ on the value axis:

$$S_t = \operatorname{diag}(\alpha_t) S_{t-1} + w_t \odot (v_t - S_{t-1} k_t) (b_t \odot k_t)^\top$$

Dimension: outer product $(w_t \odot \text{error}) \cdot (b_t \odot k_t)^\top$ is
$d_v \times d_k$. $w_t$ scales the $d_v$ dimension (which components of the
error get written), $b_t$ scales the $d_k$ dimension (which features of the key
trigger erasure). Collapsing $w_t$ and $b_t$ back to scalars recovers KDA;
collapsing $\alpha_t$ to a scalar recovers standard Gated DeltaNet.

**Correction (review log §11.7)**: "collapsing $w_t$ and $b_t$ back to scalars
recovers KDA" describes a relationship, not an identity — Gated DeltaNet-2's own
abstract states it *generalizes* prior work "(Gated DeltaNet **and** Kimi Delta
Attention)". KDA is a separate, prior architecture, not this paper's own scalar
special case under a product name. Do not write "KDA = Gated DeltaNet-2"
anywhere downstream of this file.

DOI: [10.48550/arXiv.2605.22791](https://doi.org/10.48550/arXiv.2605.22791)
(Gated DeltaNet-2: Decoupling Erase and Write in Linear Attention)

## 5. Test-Time Training (TTT) equivalence

Demonstrates that updating an internal model via inner-loop gradient steps is
exactly equivalent to learning a linear attention operator. By unrolling the
TTT update rules, the state matrix $S_t$ mirrors the fast weights, and the
objective maps perfectly to the Delta rule sequence projection. This allowed
researchers to drop the heavy TTT overhead and chunk-parallelize it like
standard linear attention.

The TTT inner loop uses a reconstruction loss (predict $x_t$ from $x_{<t}$),
which connects to the project's free-energy / predictive-coding framework:
reconstruction loss = negative log-likelihood = variational free energy under
a generative model (Friston 2010).

DOI: [10.48550/arXiv.2602.21204](https://doi.org/10.48550/arXiv.2602.21204)
(Test-Time Training with KV Binding Is Secretly Linear Attention)

---

## 6. Relevance to the libertad project

### 6.1 Three attention forms

The project now encompasses three distinct attention forms:

| Form | Normalized? | Recurrent? | Project presence |
|------|-------------|------------|-----------------|
| softmax$(QK^\top/\sqrt{d})\,V$ | yes ($Z$) | no | main paper §2 |
| $\varphi(Q)\,(\varphi(K)^\top V)$ (Performer) | no | no | `linear-attention-quadratic-free-energy.md` |
| $S_t = \alpha S_{t-1} + \beta(v - S_{t-1}k)k^\top$ | no | **yes** | this file |

The softmax form is the parallel, normalized case; the delta-rule form is the
recurrent, unnormalized case. They coincide when the sequence has length 1
($S_1 = V_1$ if $k_1 = 1$, $\beta = 1$). The TTT paper bridges the Performer
and delta-rule forms.

### 6.2 Three nested timescales

The project's core story has two timescales (fast attention layer, slow rule
gradient). The delta rule adds a middle one — the forward pass itself is
learning:

| Scale | Project | Delta rule |
|-------|---------|------------|
| per token ($t$) | — | $S_t = S_{t-1} + \beta \cdot \text{error} \cdot k^\top$ |
| per layer (seq) | $b = \text{softmax}(QK^\top/\sqrt{d})\,V$ | $S_T$ acts as accumulated memory |
| per training step | $\theta \leftarrow \theta - \eta_s \bar{g}(\theta)$ | same (updates $W_q, W_k, W_v$) |

The middle scale is **missing** from the project's current ontology. The "fast
layer" is not atomic — it has internal structure that is *already optimization*.
This changes the claim "the slow rule game is the only learning" to "learning
happens at every timescale, just at different rates."

**Caution (review log §12.A3)**: this framing is fine for the *fast* layer, but
does **not** extend to the slow layer. `etapa-4-teorema.md` establishes the
slow-layer update $\bar g$ is a *pseudo-gradient*, not a true gradient ("en
general no es un gradiente: es un juego, no un descenso") — the TTT
gradient-equals-attention identity requires a genuine gradient and cannot be
applied one level up to claim the slow game itself "is just another attention
layer." That specific extension (originally floated in an earlier draft of
§7.4 below) is rejected; see the review log.

### 6.3 Prediction error as the project's gap $s = u - v$

The project defines $s = u - v$ (gap between environment response and effort).
The delta rule error $e_t = v_t - S_{t-1} k_t$ is the same gap, measured as
prediction error. The project's tricotomy ($\gamma < 1$ converges, $\gamma = 1$
critical, $\gamma > 1$ diverges) maps to the delta rule's recurrence
coefficient:

$$|\alpha - \beta k^2| < 1 \quad \text{converges (Zenón)}$$
$$|\alpha - \beta k^2| = 1 \quad \text{critical (cinta)}$$
$$|\alpha - \beta k^2| > 1 \quad \text{diverges (Reina Roja)}$$

**Correction (review log §12.A2) — the mapping below is wrong, kept for the
record.** ~~The decay rate $\alpha$ maps to the identity strength $\lambda'$.
The learning rate $\beta$ maps to $1-\gamma$ (the coupling margin). Identity
strength IS the forgetting factor on the fast weights.~~ $\beta$ is a
model-emitted learning rate (endogenous); $\gamma=u'(v)$ is the environment's
reaction-curve slope (exogenous, per Definición 3) — mapping the *recurrence's*
stability coefficient to $\gamma$ repeats the exact endogenous/exogenous
category error §11.3 already caught for $b_t$. The $\alpha\leftrightarrow\lambda'$
leg is fine (both endogenous). The correct home for $|\alpha-\beta k^2|<1$ is
hypothesis la estabilidad rápida/$\rho(A)<1$ — the fast layer's own stability condition, already
formalized in `linear-attention-quadratic-free-energy.md` — not the exogenous
$\gamma$-tricotomy.

---

## 7. 2nd and 3rd order effects

### 7.1 Gated DeltaNet-2's erase/write decoupling = the two freedoms architecturally realized (cross-validation)

**Corrected (review log §11.3) — see below before reading this section.** The
$b_t\leftrightarrow\gamma$ leg is a category error (endogenous gate vs.
exogenous environment property); only the $w_t\leftrightarrow\lambda'$ leg
survives.

The project distinguishes:
- **Freedom-of-goal** ($1-\gamma$): ability to act effectively on the environment
- **Freedom-of-continuation** ($|\lambda|$): ability to preserve identity

Gated DeltaNet-2 has concrete per-token gates:
- ~~**Erase gate $b_t$** on keys: controls what the environment can force-forget,
  analogous to $\gamma$ (coupling / resistance to the person's write)~~ — rejected,
  see correction above.
- **Write gate $w_t$** on values: controls what the agent preserves, analogous
  to $\lambda'$ (identity / self-determination) — this leg survives (both endogenous).

Gated DeltaNet-2 exists because tying erase and write to a single scalar
restricts expressivity. ~~The project reaches the same conclusion:
freedom-of-goal and freedom-of-continuation are independent axes, not two ends
of one spectrum. Conflating them is the central error of naive "freedom"
definitions. This is **cross-validation from the architecture literature**: the
decoupling was found empirically necessary by both routes.~~ Narrowed: the
decoupling shows two *endogenous* controls ($b_t$, $w_t$) are both necessary —
it does not cross-validate the endogenous/exogenous ($\lambda'$/$\gamma$) split,
since $\gamma$'s exogenous half has no architectural counterpart in these gates
at all.

**Testable claim, narrowed**: a Gated DeltaNet-2's learned write gate $w_t$ can
be interpreted as a measure of $\lambda'$ at the per-token level. The erase
gate $b_t$ cannot be interpreted as measuring $\gamma$ directly — at most it
reflects the model's endogenous *belief about* or *response to* $\gamma$, not
$\gamma$ itself, since $\gamma$ can only be identified by varying $v$
(Observación 2 / persistent excitation), which a single forward pass at fixed
input does not do.

### 7.2 Gate collapse four-quadrant analysis

**Corrected three times (review log §12, Task B; §12.C; §17 session continued) —
rescued under a different reading, then made precise against the actual recurrence.**
The original "project analog" column leaned on the rejected $b_t\leftrightarrow\gamma$
mapping in every row and does not survive (§11.3). A second Opus pass found a
type-correct replacement: both $b_t$ and $w_t$ are endogenous gates, and the paper
already has an endogenous combinatorial-complexity object built from exactly this
alphabet — the Levenshtein edit set {insert, delete, substitute, match} (Apéndice H.9,
corrected 2026-08-19, was "J.9" — Apéndice J no longer exists, merged into H;
`sources/meme-levistein-complexity.md`, `sources/complejidad-combinatoria.md` §8).

**Algebraic check against the actual GDN-2 recurrence (§4 above) — the four-quadrant
table does not hold literally, only the (1,1) cell does.** Writing the update entrywise,

$$S_t[i,j] = \alpha_t[i]\,S_{t-1}[i,j] + w_t[i]\cdot e_t[i]\cdot b_t[j]\cdot k_t[j],
\qquad e_t := v_t - S_{t-1}k_t,$$

the write term is a **product** $w_t[i]\cdot b_t[j]$: it is nonzero only when *both*
gates fire at $(i,j)$. So $(b{=}1,w{=}0)\Rightarrow$ no update at all at that entry —
erasure is actually governed by the separate decay $\alpha_t[i]$, not by $b_t$ alone.
Only the **(1,1) = substitute** cell is a literal state-transition match; "delete" and
"insert" in the table below are qualitative labels for asymmetric information flow
(which axis is gated open), not literal edit operations on $S_t$.

| $b_t$ (erase) | $w_t$ (write) | Regime | Levenshtein edit | Literal? |
|---------------|---------------|--------|----------------|----------|
| $\approx 1$ | $\approx 1$ | pure learning | **substitute** (erase-then-write) | yes, exact |
| $\approx 0$ | $\approx 0$ | identity preservation | **match / no-op** | yes, exact |
| $\approx 1$ | $\approx 0$ | pure destruction | ~~**delete**~~ no update fires here | no — see below |
| $\approx 0$ | $\approx 1$ | hyper-assimilative | ~~**insert**~~ no update fires here | no — see below |

**Where delete and insert actually live, found in the theory's own vocabulary (§17,
session continued) and Coq-verified
(`coq/theories/DeltaRuleSequence.v`, section `DeleteInsertSubstitute`).** Restoring the
decay term gives the full entry
$S_t[i,j]=\alpha_t[i]S_{t-1}[i,j]+w_t[i]e_t[i]b_t[j]k_t[j]$. Two things fall out that the
gate-quadrant table conflated:

- **Delete belongs to $\alpha_t$, not to $(b_t,w_t)$.** With $\alpha_t[i]=0$ and no write
  firing, $S_t[i,j]=0$ unconditionally — driven to exactly the state Definición 6 already
  names **vacío** ("la órbita converge a un estado degenerado designado: ... el origen,"
  paper.md:1587). Delete is a decay-mechanism fact, Coq-proved as
  `delete_is_decay_to_vacio`.
- **Insert vs. substitute is not a gate-pattern distinction — both fire on
  $(b{=}1,w{=}1)$.** They're distinguished by whether the target was already vacío
  ($S_{t-1}[i,j]=0$) or occupied ($S_{t-1}[i,j]\neq0$) *before* the write: writing into a
  vacío entry is a literal insert (content from nothing — `insert_from_vacio`, Coq-proved,
  requires $e_tk_t\neq0$ so something real gets written); writing into an occupied entry
  is substitute (`substitute_on_occupied`, Coq-proved). Same $(b,w)=(1,1)$ gate pattern,
  disjoint precondition on prior state — the paper's own vacío/occupied distinction
  (Definición 6) is the right classifier, not the gates.
- **Match/no-op** is $\alpha_t=1$ (no decay) with no write firing — full retention,
  Coq-proved as `match_is_full_retention`.

So the corrected four-way split is (decay=0 ∨ decay=1) × (vacío ∨ occupied before write),
not (erase-gate ∨ write-gate) as originally drawn — a materially different, and now
theory-internally grounded (Definición 6), classification. The previously "unstable?
open question" hyper-assimilative corner was mislabeled: under this recurrence there is
no cell where $b_t\approx0$ still fires a write, so any IIR-drift concern
(`gaps-demostrados.md` §1.5) has to trace to $\alpha_t$ staying near 1 while writes
repeatedly land on already-occupied entries (unbounded accumulation via `substitute`
repeated), not to an "insert-only" corner that doesn't exist in this recurrence.

**A second, simpler account of delete/insert — user's suggestion, checked against
existing project vocabulary (session continued), Occam's razor favors this one.**
The account above needs the full delta-rule/GDN-2 apparatus (decay $\alpha_t$, gates
$b_t,w_t$). This one needs only the paper's already-existing plain softmax attention
and slow-game machinery — no delta rule required at all.

*Delete as dilution/centrality, not decay.* $w_i=e^{\alpha_i/T}/Z$, $Z=\sum_je^{\alpha_j/T}$.
Holding $\alpha_i$ fixed, adding more comparably-strong competing alternatives (larger $m$)
shrinks $w_i$ by pure competitive normalization — no decay parameter needed. In the fully
uniform limit (all valences equal, no distinguishing signal), $w_i=1/m$ exactly — literally
"1 token in 10 is 1/10, 1 in 1000 is 1/1000." This is **not a new mechanism** — it is
the paper's own **⟨s⟩ pole** (Apéndice D, paper.md:1536-1538): "⟨s⟩ es el extremo de
máxima incertidumbre... la distribución de pesos más honesta... es la de máxima
entropía," i.e. $H(w)$ at its ceiling. So dilution-as-forgetting is "moving toward ⟨s⟩,"
structurally the **opposite** pole from the $\alpha_t$-decay-to-vacío reading above
(which collapses toward ⟨/s⟩, minimum entropy/certainty). Apéndice D already names both
extremes; this reading assigns "delete via crowding" to one of them and "delete via
decay" to the other, rather than needing a new construct for either.

*Insert as a new significado/significante (Wittgenstein, meaning-as-use) — a slow-layer
phenomenon, not a fast-layer one.* The paper already licenses reading $w$ as "quantified
usage-in-context" via Wittgenstein's meaning-as-use thesis (paper.md:1006-1009,
`sources/godel-lagrange-wittgenstein.md` §2: "los pesos $w=\text{softmax}(\langle
N,C\rangle/\sqrt d)$ sobre el contexto son una cuantificación del uso-en-contexto").
Under that license, a genuinely *new* symbol entering the vocabulary is a new
distinguishable direction $C_i$ that starts being used (gets nonzero, distinguishable
weight) where none existed before. Since $C_i:=W_ke_i$ (Definición 1), a new $C_i$
requires $W_k$ itself to change — a rule change, i.e. the **slow layer** ($\theta$-space,
§4.5). This matches the paper's own text exactly (paper.md:487-488): "mover la regla,
entonces, mueve indirectamente qué configuraciones $C_i$ el otro jugador lee" — the slow
game already controls which symbols are legible at all. So insert, in this stronger
sense, is a $\theta$-space event, not a per-token gate event.

*Scope distinction, stated honestly rather than glossed over.* This "insert" (a new
symbol entering the alphabet $A$ itself) is **not the same operation** Levenshtein
distance is defined over (inserting an existing-alphabet symbol at a new position in a
fixed-alphabet sequence, H.9's actual scope, paper.md:2221-2222: "el alfabeto $A$" is
fixed throughout the Lema). Call this "basis-insert" to keep it distinct from H.9's
"sequence-insert." Basis-insert is evocative and well-grounded but is an **explicit
extension beyond H.9's current scope**, not something H.9 already covers — flagging
this rather than conflating the two, consistent with this file's own discipline
elsewhere (§7.1, §8.1).

**Literature check on that caveat (user's request, session continued): does edit
distance actually generalize past H.9's finite/fixed-alphabet scope? Yes, on both axes,
with real citations.** H.9's own Lema is explicitly restricted to "configuraciones 1D de
**soporte finito**" (paper.md:2221) — finite support is the bounded side of Definición
6's destinos (vacío, atractor-fijo, ciclo, complejidad-marginal, caos-acotado); **escape**
is the unbounded/infinite-support side, and H.9 as written doesn't cover it. This is
structurally the same finite/infinite split as Carse's finite/infinite games (already
cited, Apéndice D) and as $A$ itself being fixed vs. growing (basis-insert). Checked the
literature for both axes rather than assuming either is a dead end:

- **Infinite sequence length (the escape/unbounded-orbit axis).** Ben Ramdhane and
  Guillon (2022), "Cellular automata and substitutions in topological spaces defined via
  edit distances" (arXiv:2203.16226), study cellular automata directly on the **full**
  space of infinite sequences (no finite-support restriction) using the **Feldman
  pseudo-metric** — the Besicovitch pseudo-metric (asymptotic Hamming distance over
  longer and longer prefixes) with Hamming replaced by Levenshtein — and prove CA are
  **Lipschitz** in this metric. This is precisely the extension H.9 needs to reach
  escape: a real, published, peer-reviewed generalization of Levenshtein-for-CA past
  finite support, not a dead end. Separately, Fisman, Grogin, Margalit and Weiss give
  $\omega$-ned, a **normalized edit distance on infinite words** proven to be a genuine
  metric (CSL 2023, doi:10.4230/LIPIcs.CSL.2023.20; the finite-word uniform-cost version
  it builds on is proven a metric in arXiv:2201.06115, closing a prior open gap about the
  triangle inequality). Different formal object (words vs. CA configurations) but the
  same underlying fact: edit distance on infinite/unbounded sequences is a settled,
  provably-metric construction in the literature, not informally "undefined at infinity."
- **Infinite alphabet size (the basis-insert axis).** Wong and Chandra (1976), "Bounds
  for the string editing problem" (*Journal of the ACM* 23(1):13-16,
  doi:10.1145/321921.321923), is the classical result here: for an unrestricted/infinite
  alphabet, if symbol operations are restricted to equality tests, $\Theta(nm)$
  operations are necessary and sufficient — string-editing complexity over infinite
  alphabets is exactly characterized, not open. For structure *beyond* equality-testing
  (e.g. a genuinely new symbol entering with its own relations to existing ones, closer
  to basis-insert's spirit), Bojanczyk and Klin's nominal-sets automata theory (arXiv:1402.0897)
  gives a rigorous modern framework for computation over infinite alphabets via
  orbit-finite state spaces — the natural formal home if basis-insert were ever
  developed into automata/complexity terms rather than left as a paper's own vocabulary
  extension.

**What this settles and what it doesn't.** It settles that the scope caveat is not a
mathematical dead end — real, verified literature extends edit distance past both of
H.9's current restrictions (finite support, fixed alphabet), and does so as provable
metrics, matching the "same correlation" the user suspected between finite/infinite
cellular-automata memory and finite/infinite games. It does **not** by itself connect
either paper to *this* project's specific machinery (Definición 6, H.9's own
translation-quotient construction, the CA↔attention bridge of Proposición 5/14) — that
connection is a genuine further step, not yet done, and should go through the same
creative→rigorous-match→Coq-if-applicable pipeline as every other candidate in this log
before being proposed for the paper.

**That further step, taken (review log §21).** A CA with finite neighborhood, started
from finite support, has finite support at *every finite $t$* even along an escape
trajectory (linear light-cone growth) — so H.9's Lema is pointwise valid throughout
escape; what's missing is an *asymptotic* statement (behavior as $t\to\infty$), exactly
what the Feldman pseudo-metric is for, at the cost of metric strength (pseudo- vs.
genuine metric — a real tradeoff, not glossed over). Formalized and Coq-verified in
`coq/theories/LevenshteinHammingBound.v`: the Hamming-distance bound H.9 cites
informally (`edit_le_hamming`), and the exact finite-list argument behind H.9's $w(C)$
well-definedness (`trim_left_idempotent`) — both `Qed`, 0 errors.

**The formal connection itself, worked out and Coq-verified (session continued) — a real
limit, not a free extension.** The Besicovitch/Feldman pseudo-metric averages
disagreement over a growing window, divided by window size:
$d_B(x,y):=\limsup_{n\to\infty}\frac{1}{2n+1}d(x|_{[-n,n]},y|_{[-n,n]})$ (Hamming for
Besicovitch, Levenshtein for Feldman). For any two **finite-support** configurations —
the exact objects H.9's Lema is about — this pseudo-metric is not merely small, it is
**identically zero**, and this is now a proved fact, not an estimate: two finite-support
configurations agree outside some fixed radius $R$ (the larger of their two supports),
so the disagreement inside any window of radius $n\ge R$ is bounded by the same constant
$2R$ regardless of how large $n$ grows — proved as `edit_padded_bounded_by_core_disagreement`
(builds on `edit_le_hamming` and a new lemma, `hamming_append_same_suffix`: appending an
identical suffix to two lists never changes their Hamming distance, so the "extra
agreement" from a growing window adds nothing). Dividing a constant by $2n+1\to\infty$
gives $0$.

**What this means for H.9's own motivating question, stated precisely.** F.4's
alcanzabilidad question and H.9's Lema are both about the distance from an evolving
orbit $C_t$ to a **fixed** finite comparison pattern $\tilde C$. The Feldman pseudo-metric
gives **zero** for that comparison, always, once $C_t$'s support exceeds $\tilde C$'s —
not because they become close in any useful sense, but because the pseudo-metric's own
normalization drowns out any finite (even unboundedly growing but sub-linear-density)
difference. So Feldman does **not** answer H.9's question for escape orbits; it answers
a different one — the asymptotic *density* of disagreement between two genuinely
unbounded objects (two escape orbits compared to *each other*, or to a bi-infinite
non-quiescent reference), not an escape orbit compared to a finite target. This is a
real, checkable limit on "just extend H.9 via Feldman," found by doing the connection
rather than assuming it, and it's the honest answer to why H.9 and the Feldman
literature don't simply compose: they answer different questions, not the same question
at different scales.

*Which account is better?* By Occam's razor: this second account reuses only
already-existing paper machinery (§2's softmax, Apéndice D's $H(w)$/⟨s⟩/⟨/s⟩, §4.5's
slow game, the puente simbólico) and needs no delta-rule apparatus, so it is the more
general and more economical home for delete/insert semantics in the theory overall. The
first (Coq-verified, GDN-2-specific) account should be read as *one particular
architecture's realization* of a narrower, fixed-dimension special case, not as the
primary story.

**What does survive rigorously, and is stronger than the table**: the (1,1) update
magnitude is $|e_t[i]|=|v_t[i]-(S_{t-1}k_t)[i]|$ — exactly the delta rule's own
minimized loss $L=\frac12\|S_{t-1}k_t-v_t\|^2$ (§1 above), evaluated coordinatewise.
This is *algebraically identical* to H.9's embedding-weighted edit cost
$c(x,y):=\|\phi(x)-\phi(y)\|$ with $\phi=W_v$ (paper.md:2303-2320) — the same choice the
paper already calls "motivated" because $V$ enters $b=\sum w_iV_i$ **linearly**, so
$\|V_a-V_b\|$ genuinely bounds the conducta perturbation (paper.md:2319-2320). So: **the
delta rule's own training loss literally is an H.9-Addendum-style weighted edit cost,
with $\phi=W_v$, no analogy required** — this is the correct, narrower claim to keep;
it replaces the four-quadrant table as the load-bearing connection, ties the memory's
expressivity to the project's existing combinatorial-complexity framing, and needs no
$\gamma/\lambda'$ mapping at all.

**Made explicit (§17, session continued).** Stated as a lemma, so the identity is
checkable rather than asserted in prose:

> **Lemma (delta-rule loss = H.9-Addendum edit cost, $\phi=W_v$).** Let $c(x,y):=\|\phi(x)-\phi(y)\|$
> be H.9-Addendum's embedding-weighted elementary edit cost (paper.md:2303-2304), and let
> $L(S_{t-1})=\frac12\|S_{t-1}k_t-v_t\|^2$ be the delta rule's one-step regression loss
> (this file, §1). Fix $\phi=W_v$, so that $v_t=\phi(a_t)$ and $(S_{t-1}k_t)_t=\phi(\hat a_t)$
> are both value-embeddings of a "true" token $a_t$ and the memory's current read
> $\hat a_t$ at that position. Then, treating each coordinate of the read as an
> elementary edit target,
> $$2L(S_{t-1}) = \|v_t - S_{t-1}k_t\|^2 = c(a_t,\hat a_t)^2,$$
> i.e. the delta rule's own minimized loss **is** (twice) the squared H.9-Addendum edit
> cost between the target value and the memory's current prediction, under the same
> $\phi=W_v$ choice the paper already motivates. *Proof.* Immediate from the two
> definitions and $c(x,y)=\|\phi(x)-\phi(y)\|$: substitute $\phi(a_t)=v_t$,
> $\phi(\hat a_t)=S_{t-1}k_t$ into $c(a_t,\hat a_t)^2=\|v_t-S_{t-1}k_t\|^2=2L(S_{t-1})$. $\blacksquare$
>
> **Scope, stated precisely.** This identifies the delta rule's *loss function* with a
> *single elementary edit cost*, not with a full edit-distance recursion (no DP over a
> sequence of such costs is claimed here — see §8.4 below for why that further step does
> not hold). It is exact only under $\phi=W_v$; the $\phi=W_k$ (key-side) reading is
> explicitly *not* claimed, matching H.9-Addendum's own caution (paper.md:2320-2321) that
> the two readings "no están igualmente motivadas."

### 7.3 OSDN's hypergradient as continuous probing — collapses probe/act

**Rejected as originally stated (review log §12, Task A4 + Task B); sharpened,
not rescued, in §12.C (session continued).** The argument below claims the
hypergradient eliminates the probing cost $F$. This contradicts the project's
non-identifiability result: $\gamma$ is non-identifiable at constant effort
(Observación 2) and requires *varying* $v$ (persistent excitation) to identify.
A hypergradient computed within a single forward pass at fixed input supplies
no $\Delta v$, so it cannot probe the exogenous $\gamma$ — at most it
meta-learns the endogenous curvature $\beta$. The follow-up pass considered
whether framing the probe as "a gradient" (via the $S_J$ potential-gradient
reading in §7.4) could rescue this — it does not: a hypergradient is a gradient
*at one operating point*, giving only the local $S_J$-block self-sensitivity
(endogenous, diagonal). Identifying the exogenous coupling needs a **second**
operating point (Obs. 2's $\Delta v$, and Proposición 17's explicit two-level
probe that perturbs and lets the fast layer re-equilibrate) — the same
off-diagonal cross-term that A1 already noted OSDN's diagonal preconditioner
$D_t$ drops ($-ww^\top$). Same barrier, one level up; A4 stands. Kept below for
the record, corrected reading follows.

The project has a hard separation: you either act (pursue goal) or probe (SPRT
over $\gamma$, paying cost $F$). OSDN learns its preconditioner via
hypergradient — a second-order signal extracted from the same forward pass.
~~The probe IS the action.~~ This does *not* eliminate the cost $F$ of probing
exogenous $\gamma$: it demonstrates a route to continuously estimate an
*endogenous* quantity (curvature/$\beta$) without a separate exploration phase,
which is a real but narrower result than originally claimed. ~~OSDN provides
the mechanism: if $\beta$ (learning rate) IS $1-\gamma$ (coupling margin), then
meta-learning $\beta$ via hypergradient is simultaneously probing $\gamma$.~~
— rejected, see §6.3 correction ($\beta\neq 1-\gamma$).

### 7.4 TTT equivalence = the slow rule game is just another attention layer

**Downgraded from flat rejection to conditional (review log §12, Task A3; refined
in §12.C, session continued).** `etapa-4-teorema.md` establishes the slow-layer
update $\bar g$ is a pseudo-gradient, not a genuine gradient in general — but the
paper's own $J=S_J+A$ decomposition (Proposición 7) splits it into a symmetric
part $S_J$, which *is* the Hessian of a genuine potential (a true gradient), and
an antisymmetric part $A$, which is not the gradient of any scalar. So the
TTT gradient-equals-attention identity transfers **exactly on the $S_J$
component** and fails **exactly where $A\neq0$** — the Reina Roja de reglas
regime this paper already isolates as the rotational-failure case. This is a
sharper, more useful statement than a flat rejection: not "never," but "iff
$A=0$ (cooperative/potential game, $S_J\succ0$)."

The TTT paper proves inner-loop gradient updates = linear attention. If the
project's slow rule gradient ($\dot{\theta} = -\bar{g}(\theta)$) is unrolled, it
becomes another attention layer, one level up — **conditionally**, only on the
$S_J$ (potential) component of the game, i.e. only when $A=0$. When $A\neq0$
(Reina Roja de reglas), the antisymmetric part has no scalar potential to unroll
as a loss, so the recursive-attention picture breaks down exactly there. This is
narrower than "the project's two-level hierarchy is a depth-2 case of a
potentially unbounded fractal" (rejected as a general claim) but gives a precise
condition under which a weaker version holds. The *fast*-layer version of "not
atomic, has internal timescale structure" (§6.2 above) is unaffected by this and
remains unconditionally valid.

**Precision 1: the "neighborhood" is not espacio vital (§17, session continued).**
Proposición 7's reading ("si $J(\theta)$ fuese simétrico en todo un entorno,"
paper.md:714) needs $A\equiv0$ in a **neighborhood of $\theta^*$ in rule-space
$\Theta$**, not merely at the point, for the Poincaré-lemma argument to give a local
gradient. This neighborhood is explicitly *not* espacio vital: the paper states
directly that "el juego lento no camina por el espacio vital, camina por el espacio
de las formas que ese espacio vital puede tomar" (paper.md:492-493) — espacio vital
is Definición 1's $x/p$-space (paper.md:120); $\Theta$ is one level above it. Worth
stating explicitly since the two are easy to conflate and the review log's H.12
candidate (§13) depends on getting this right.

**Precision 2: the specific lemma still missing before this is a proof, not an
argument (§17, session continued).** Poincaré's lemma gives only *local existence*
of a potential $\Psi$ with $\nabla\Psi=\bar g$ near $\theta^*$ when $A\equiv0$ in that
neighborhood. It does **not** give that $\Psi$ has the quadratic form the TTT
identity's own hypotheses require ($L(S)=\frac12\|Sk-v\|^2$-type, this file §1). The
missing step, stated precisely rather than left as "needs more rigor": show $S_J$ is
locally *constant* near $\theta^*$ (equivalently, that $\Psi$ is quadratic, not just
some arbitrary potential) — only then does the TTT theorem's hypothesis actually
match, and the recursive-attention reading becomes a genuine transfer rather than a
structural resemblance. No Coq exists for this (`DeltaRuleSequence.v` covers only the
1D scalar delta-rule case, unrelated to $\Theta$-space potentials).

### 7.5 The delta rule $S_t$ as the Lewinian life space

Lewin's field theory: $B = f(P, E)$ at a given time. The delta rule: $S_t = f(S_{t-1}, (k_t, v_t))$ — the new state is a function of the old state and the new experience. The "life space" is a compressed representation of all past experiences, updated by gradient descent on each new experience's prediction error. This is the project's rational belief-updating mechanism made explicit: the person is approximately Bayesian (SGD on quadratic loss = Bayesian posterior under Gaussian likelihood).

---

## 8. Missing links

### 8.1 Bridge between delta-rule $S_t$ and project's $S = V \cdot N$

**Rejected (review log §12, Task B) — wrong pairing, wrong type.** The
argument below is mathematically self-consistent but bridges the wrong
objects: the project's $S=V\cdot N$ (NUCLEO, softmax numerator vector
$\sum_i \exp(\langle N,C_i\rangle/\sqrt d)V_i$) pairs **query·key** ($N\cdot C$),
while the trace below pairs **value·key** ($v_t\cdot k_t$) — different
variables entirely, not a generalization of the same bilinear form. The
correct bridge is the one §8.2 already names: $S_t$ is the linear-attention KV
memory $\varphi(K)^\top V$, and the project's numerator is the readout
$\varphi(Q)\cdot S_t$. Route any future bridge through
`linear-attention-quadratic-free-energy.md`, not through this trace argument.

The delta-rule state $S_t$ after processing a sequence is:

$$S_T \approx \sum_{t=1}^T \beta_t (v_t - S_{t-1} k_t) k_t^\top$$

For a steady-state approximation $S^*$, this is approximately $\sum w_t v_t k_t^\top$.
Taking the trace (sum of diagonals) gives $\sum w_t \langle v_t, k_t \rangle$,
which is ~~the project's $S = V \cdot N$ restricted to the diagonal~~ **not**
the project's $S=V\cdot N$ — see correction above; the pairing is wrong.

### 8.2 Cross-reference to the Performer-form linear attention

The `linear-attention-quadratic-free-energy.md` source uses the Performer form
$b = \varphi(Q)(\varphi(K)^\top V)$ — parallel, non-recurrent. The delta-rule
form here is sequential and recurrent. The TTT paper proves equivalence under
unrolling. The project should cite both as two views of the same linearized
regime: the parallel view for analysis (closed-form Jacobians), the recurrent
view for implementation (linear-memory inference).

### 8.3 TTT loss function and the free-energy principle

**Corrected, kept (review log §12, Task B) — the bridge is real but the
target must be the linear-attention $\mathcal F$, not softmax's.** Softmax's
$\mathcal F=-\ln Z$ (log-sum-exp) is not quadratic; the quadratic $\mathcal F$
belongs specifically to the linear-attention regime, as
`linear-attention-quadratic-free-energy.md` already states. This section's own
Gaussian-likelihood caveat already lands it there — scope the claim to that
regime explicitly, not to "the project's $\mathcal F$" in general. Also ties to
§3's correction above: the Hessian of that quadratic $\mathcal F$ = Fisher
information = the same covariance object OSDN's $D_t$ estimates.

The TTT paper uses a reconstruction loss; the project uses $\mathcal{F} = -\ln Z$.
Bridge: reconstruction loss = negative log-likelihood. Under a linear generative
model with Gaussian likelihood, the negative log-likelihood is quadratic —
exactly the linear attention + quadratic $\mathcal{F}$ of
`linear-attention-quadratic-free-energy.md`.

**This explicit statement already exists — found, not new (review log §23, session
continued).** `manuscript/paper.md` Apéndice C (lines 1466-1484) already proves exactly
this: the Tweedie denoiser $\hat x_t(x)=\tanh(x/t)$ for two-point Gaussian-convolved
data *is* Definición 1's conducta at $T=t$, with score $s_t(x)=(\hat x_t(x)-x)/t$ —
Coq-verified (`DiffusionDenoiser.v`), cited (Chen 2026, Efron 2011, Ramsauer et al.
2020), status "Promovida" in `sources/diffusion-noising-perturbation.md`. No new claim
needed for the paper; cite Apéndice C directly here instead of leaving this "implicit."

### 8.4 The $T\to0$ bridge between free energy and Levenshtein — made precise, kept narrow (§17, session continued)

The user asked whether Levenshtein should have a bigger role via a $T\to0$ unification
with attention's free energy. Checked with actual numbers, not just structural
resemblance, applying Occam's razor to pick the narrower of two possible claims.

Using the paper's general form $\mathcal F(T)=-T\ln Z$ (paper.md:1444) with
$c_j:=-\alpha_j$ as a "cost": $\mathcal F(T)=-T\ln\sum_je^{-c_j/T}\to\min_jc_j$ as
$T\to0^+$ — the standard soft-min identity, with rate
$0\le\alpha_{i^\star}-(-\mathcal F(T))\le T\ln m$ ($m$ alternatives; elementary
log-sum-exp bound). Compare Proposición 14(ii)'s rate for $b(T)$ itself:
$|b(T)-V_{i^\star}|\le2V_{\max}(m-1)e^{-g/T}$ — **exponential** in $1/T$, gated by the
Gram self-dominance gap $g$. So $\mathcal F$ and $b$ converge at genuinely *different*
rates (linear-in-$T$ vs. exponential-in-$1/T$) — a real difference, not the same
collapse restated.

**Occam's-razor choice between two possible claims**: (a) "attention computes a soft
edit distance" — broader, would need attention's single softmax to realize a genuine
2D DP recursion, which it structurally does not (no recursion, one static softmax over
$m$ alternatives); or (b) "$\mathcal F$ and soft-Levenshtein share the same soft-min
primitive $-T\ln\sum\exp(-c_i/T)$, applied to different structures (one-shot vs.
recursive)" — narrower, requires no extra assumption, and is the claim that actually
survives the rate check above. **(b) is the one to keep.** The shared object is the
*operator*, not the *recursion*: attention does not itself compute Levenshtein
distance, but the same primitive that collapses $\mathcal F\to-\alpha_{i^\star}$ at
$T\to0$ (linear rate) is the one soft-DTW-style relaxations use to collapse a genuine
edit-distance recursion to hard Levenshtein (also at $T\to0$, but over a different,
recursive structure, where H.9′'s $\bar d$ already lives). Where a sequence/DP axis
exists (the CA orbit $C_t$ of H.9′, or the delta-rule state history of §8's cost
identity above), the same limiting operator is doing the work in both places — a real
cross-reference between Apéndice C/F and H.9′, not a new claim about Definición 1's
single-layer conducta, which does not carry a recursive structure to collapse.

**The paper already has an anchor for this, found rather than invented (§17, session
continued).** H.9′'s own Corolario (paper.md:2234-2241) already states a $T$-threshold
result linking Levenshtein $\bar d$ to Proposición 14: for $T<T^\star$ (Prop. 14(iii)),
$\psi\circ G_{att}(T)\circ\phi=F_{CA}$ **exactly**, so $d_{Ham}=0$ and therefore $\bar d=0$
between the hard orbit and its soft shadow, for every $t$ — "la cota de Levenshtein es
compatible con (queda dominada por) la cota exponencial de la Proposición 14 en ese
régimen." This is a *sharper, exact-equality* statement below a threshold, not an
asymptotic soft-min limit — different in kind from the rate comparison derived above.
The two are complementary, not duplicates: H.9′'s Corolario already covers the regime
$T<T^\star$ exactly (a fact this project had already proved); the soft-min rate
comparison above is a general-$T$, generic-cost bound that doesn't need the Gram-gap
machinery Prop. 14 requires, but only gives an approximate (not exact) statement. Citing
H.9′'s Corolario as the paper's existing precedent is the right anchor for any future
remark — the soft-min framing above should be presented as extending it to the general
soft-min operator, not as a freestanding new claim.

### 8.5 Coq formalization gap

The delta rule in full matrix form ($\mathbb{R}^{d_v \times d_k}$) needs a
linear algebra library beyond the jsCoq toolchain (Coq 8.17, no MathComp). The
1D scalar case is fully formalized in `coq/theories/DeltaRuleSequence.v`
(see §9). The 2D case can be handled by flattening $S$ ($2 \times 2 \to
\mathbb{R}^4$) and using the existing Routh-Hurwitz criterion
(`coq/theories/RouthHurwitzLQ.v`).

---

## 9. Coq formalization

File: `coq/theories/DeltaRuleSequence.v` (jsCoq-compatible, Coq 8.17).

| Section | Status | What it proves |
|---------|--------|---------------|
| StandardDeltaRule | **proved** | `delta_rule_is_sgd`, `loss_gradient_at_prev`, `optimal_S` ✓ |
| GatedDeltaRule | **proved** | `gated_is_sgd_plus_decay` ✓; `alpha_one_recovers_standard` ✓ |
| OSDN (1D) | **proved** | `osdn_is_gated_delta`: in 1D, OSDN ≡ gated delta with $\beta = d_t$ ✓ |
| DeltaRuleRecurrence | proved (1) + admitted (1) | `closed_form` ✓ (geometric series, closed form); `convergent_limit` admitted (limit/convergence bound) |
| BridgeToProject | admitted (1) | `equilibrium_is_fixed_point` (needs the same $\|\alpha-\beta k^2\|<1$ fact unfolded from `Rabs`) |

**Proven result**: in 1D, OSDN's forward pass reduces exactly to the gated
delta rule with $\beta = d_t$. The novelty of OSDN is the hypergradient
meta-update for $d_t$, not the forward-pass form.

The two remaining admits (`convergent_limit`, `equilibrium_is_fixed_point`) need
a geometric-series/limit lemma beyond `lra` (a sum lemma or `Rpower` series,
absent from jsCoq.Reals without full classical analysis). All admits are
clearly marked in the `.v` file.

**2026-07-17 verification note**: the file as originally written did **not**
compile — `./coq/check.sh theories/DeltaRuleSequence.v` failed with 4 separate
tactic errors (a logically invalid case split in `loss_gradient_at_prev`, two
instances of `tactic1. tactic2.` chaining where the first tactic already
closed the goal leaving nothing for the second, and a `rewrite` issued before
the `unfold` that exposed its target in `alpha_one_recovers_standard`). All
four are now fixed and the file compiles clean end-to-end (7 `Qed`, 2
`Admitted`, 0 errors). The "9 theories, 0 admits" framing in this project's
`CLAUDE.md`/`STYLE_GUIDE.md` refers to other files; this file was not yet part
of that verified set until this fix.

### Proven equivalences

| Mapping | Status | Location |
|---------|--------|----------|
| Delta rule = one-step SGD on $\frac12\|Sk - v\|^2$ | **proved** | §1 / Coq §1 |
| Gated delta = SGD + weight decay $(1-\alpha)S$ toward 0 | **proved** | §2 / Coq §3 |
| OSDN in 1D = gated delta with learnable $\beta = d_t$ | **proved** | §3 / Coq §5 |
| Convergence $= \|\alpha - \beta k^2\| < 1$ | stated | §6.3 / Coq §2 (admitted) |
| Erase gate $b_t \leftrightarrow \gamma$, write gate $w_t \leftrightarrow \lambda'$ | ~~proposed~~ **rejected/narrowed** (§7.1, §11.3) | not formalized |

---

## 10. References

- **OSDN**: arXiv:2605.13473 / doi:10.48550/arXiv.2605.13473
- **Gated DeltaNet-2**: arXiv:2605.22791 / doi:10.48550/arXiv.2605.22791
- **TTT with KV Binding**: arXiv:2602.21204 / doi:10.48550/arXiv.2602.21204
- **Performer linear attention**: `sources/linear-attention-quadratic-free-energy.md`
- **Project main paper**: `manuscript/paper.md` §4.5 (slow rule game)
- **Recursive self-improvement (Coq)**: `coq/theories/RecursiveSelfImprovement.v`
- **Routh-Hurwitz 2×2 (Coq)**: `coq/theories/RouthHurwitzLQ.v`
- **Delta rule Coq formalization**: `coq/theories/DeltaRuleSequence.v`
- **NUCLEO.md** (project spine): `NUCLEO.md`
- **Friston 2010**: free-energy principle doi:10.1038/nrn2787
- **Fluctuation-dissipation (project)**: `sources/fluctuation-dissipation-linear-response.md`
- **Etapa 4 / slow rule game source**: `sources/etapa-4-teorema.md`
- **Recursive self-improvement (project source)**: `sources/recursive-self-improvement.md`
- **Ben Ramdhane and Guillon (2022)**: Cellular automata and substitutions in topological
  spaces defined via edit distances. arXiv:2203.16226
- **Wong and Chandra (1976)**: Bounds for the string editing problem. *Journal of the
  ACM*, 23(1), 13-16. doi:10.1145/321921.321923
- **Fisman, Grogin, Margalit and Weiss (2022)**: The normalized edit distance with
  uniform operation costs is a metric. arXiv:2201.06115
- **Fisman et al. (2023)**: A normalized edit distance on infinite words. *CSL 2023*.
  doi:10.4230/LIPIcs.CSL.2023.20
- **Bojanczyk and Klin (2014)**: Automata theory in nominal sets. arXiv:1402.0897
