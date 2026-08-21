src: user-provided synthesis (external conversation) + DOI/arXiv verification
title: Cost of failure vs. rate of learning — Finette's heuristic, RL exploration collapse, DPO gradient vanishing, GRPO
o/: Claude Code (session 2026-07-17), citations verified via WebFetch/WebSearch, not recalled

# Cost of failure vs. rate of learning

Raw material provided by the user from an external conversation, reproduced here as the
source, followed by a connection-hunting pass against this project's own machinery
(`source-integration` skill, `.claude/skills/source-integration/SKILL.md`).

## Status index — thread closed out 2026-07-18

| Claim | Verdict | Where |
|---|---|---|
| Finette's heuristic (RL exploration collapse, softmax $\tau$) | real mechanism, not a universal law | §1 |
| DPO gradient vanishing under large reward gap | confirmed, now with an explicit exponential rate | §2; Coq `SigmoidSaturationBound.v` |
| Cost-of-failure = $\gamma$ (exogenous) | **rejected** — $\gamma$ is exogenous, $\beta$/$T$/cost-knobs are endogenous | §4.2 |
| Finette's principle already in this paper | confirmed — §3.1's "control dual" passage predates this whole thread | §4.3 |
| GRPO $\leftrightarrow$ $S=V\cdot N$/FDR covariance | checked, rejected — different sample spaces | §4.4 |
| Diffusion score fills an §8.3 gap | **false alarm** — already published in paper.md Apéndice C | §4.5 (see also `delta-rule-review-log.md` §23, same mistake pattern) |
| GRPO "performs" self-distillation | narrowed — real 2026 prior art (SDPO etc.) treats distillation as *added to* GRPO, not GRPO's own baseline | §6.1 |
| Groups as espacio vital ($R$-regions reading) | **rejected** — category error, environment-side vs. agent-side | §6.2 (first pass) |
| Groups as candidate locomotions ($p^\star$-reading) | confirmed, type-correct — matches Definición 1's own $b$/tensión/locomoción gloss | §6.2 (corrected) |
| Persecution as the exact locus of "learning rate under cost" | confirmed, precisely located at Proposición 2's probe | §6.3 |
| Festinger social comparison $\leftrightarrow$ GRPO advantage | genuinely novel (no prior art), kept as unvetted `~`; similarity-hypothesis sub-claim survives, group-size numerology explicitly rejected | §6.4 |
| Self-distillation $\leftrightarrow$ predictive-coding prior/posterior cycle | confirmed via git-recovered `procesamiento-predictivo.md`, cross-checked against `delta-rule-sequence-layers.md` §7.5 for non-contradiction | §6.1 continued, §7 (process note), `procesamiento-predictivo.md` updated |
| GRPO group sampling = control-dual probe | **rejected on all three axes** (category, necessity, directionality) by independent adversarial check | §8 |

**Net**: 5 confirmed/kept, 4 rejected, 2 narrowed, 1 explicitly unvetted. Two small Coq
files added this thread (`SigmoidSaturationBound.v`, plus the unrelated
`LevenshteinHammingBound.v`/`DeltaRuleSequence.v` extensions from the parallel delta-rule
thread), all `Qed`, 0 admits. **Nothing from this thread touched `manuscript/paper.md`**
— everything stayed in `sources/`, exactly where the confirmed claims' evidentiary
weight actually warranted (mostly `~`, one `⊢`-level Coq fact). Ending here; next focus
change per user.

## 1. The claim (Finette, *Outlearn*)

Pascal Finette's heuristic: the rate of learning is inversely proportional to the cost of
failure. Not a peer-reviewed formula — a business/innovation heuristic. Two independent
lines of evidence support it without proving a single universal law:

**Psychological evidence.** Eskreis-Winkler, L. and Fishbach, A. (2022). "You Think
Failure Is Hard? So Is Learning From It." *Perspectives on Psychological Science*,
17(6), 1511–1524. doi:10.1177/17456916211059817. Verified real via direct fetch
(SAGE journals page confirmed, abstract confirmed independently via search after the
publisher blocked direct fetch with 403). Finding: failure is ego-threatening, so people
disengage from failure feedback and extract less signal from it than from success —
cognitive/emotional barriers, not a rate law.

**RL exploration collapse.** In reinforcement learning, an agent's action-value $Q(s,a)$
updates via the Bellman equation with reward $R(s,a)$; exploration probability is often a
softmax (Boltzmann) policy $\pi(a\mid s)=\exp(Q(s,a)/\tau)/\sum_b\exp(Q(s,b)/\tau)$. If
$R(s,a)\ll0$ (catastrophic failure cost), $Q(s,a)\to-\infty$, so
$\exp(Q(s,a)/\tau)\to0$ and $\pi(a\mid s)\to0$: the agent stops exploring that action, no
new data is gathered from it, and the effective learning rate for that region of the
state space collapses. This is a genuine mechanism, not a metaphor — but it is a
mechanism for *exploration* collapsing, which is a precondition for learning, not
"learning" itself in any more general sense.

## 2. Extrapolation to DPO (user's own follow-up, checked)

Direct Preference Optimization (Rafailov et al., 2023 — already cited in this project's
`manuscript/paper.md` §6.2, corrected 2026-08-19, was "Apéndice H.13" — relocated there
in a later pruning pass) hardcodes the cost-of-failure/reward-gap trade-off
into its loss directly:

$$\mathcal L_{DPO}=-\mathbb E_{(x,y_w,y_l)\sim D}\left[\log\sigma\left(\beta\log\frac{\pi_\theta(y_w\mid x)}{\pi_{ref}(y_w\mid x)}-\beta\log\frac{\pi_\theta(y_l\mid x)}{\pi_{ref}(y_l\mid x)}\right)\right]$$

Writing $r_w,r_l$ for the two implicit-reward terms, $\mathcal L_{DPO}=-\log\sigma(r_w-r_l)$.
The gradient carries a weighting factor $\sigma(r_l-r_w)$ (sign flips under
differentiation of $\log\sigma$). If the model already separates $y_w$ from $y_l$ by a
large margin ($r_w\gg r_l$), $\sigma(r_l-r_w)\to0$ and the gradient vanishes — the model
stops updating on that pair. Separately, $\beta$ controls how sharply the implicit reward
responds to a fixed log-probability-ratio gap: large $\beta$ makes any given gap look
larger to the sigmoid, saturating it sooner; the reference-model KL penalty acts as a
"safety net" whose size $\beta$ also sets.

## 3. GRPO (user's follow-up question, reference for the connection pass below)

Group Relative Policy Optimization (Shao, Z. et al., 2024, "DeepSeekMath: Pushing the
Limits of Mathematical Reasoning in Open Language Models," arXiv:2402.03300 — verified
real via search). Removes PPO's separate critic/value model. For a prompt, sample a group
of $G$ responses, score each with a reward model or rule-based verifier
($r_1,\dots,r_G$), and compute a per-response advantage by standardizing within the
group: $A_i=(r_i-\mu)/\sigma$, $\mu,\sigma$ the group mean/stdev. No absolute value
baseline is needed — the group supplies its own reference point. Roughly halves VRAM
versus PPO by removing the critic network.

---

## 4. Connection-hunting pass against this project (Claude Code, session continued)

### 4.1 DPO's $\beta$-saturation is a direct elaboration of §6.2's own structural analogy (corrected 2026-08-19, was "Apéndice H.13") — confirmed, type-correct

`manuscript/paper.md` H.13 (line 2387) already states: "$\beta$ juega el mismo papel que
la temperatura $T$ de la Definición 1: controla cuán abrupta es la respuesta del sistema
a una diferencia de puntaje entre alternativas, con $\beta\to\infty$ análogo a $T\to0$."
The user's gradient-vanishing argument above is not a new claim against the paper — it is
the DPO-side elaboration of exactly that already-declared analogy: $\beta\to\infty$ (or
equivalently a large reward gap at fixed $\beta$) drives $\sigma(r_l-r_w)\to0$, the DPO
analogue of the paper's own $T\to0$ hard-argmax collapse (Proposición 5/14). Both $\beta$
and $T$ are **endogenous, design-side** parameters (chosen before training/inference, not
measured from the environment) — same category, no mismatch. H.13 itself is careful to
flag the identification as structural only (`~`, not `⊢`): "DPO no tiene un segundo
jugador que reescribe reglas... la identificación es sólo estructural." That caveat
applies here too — the gradient-vanishing mechanism is real and checkable within DPO's
own math, but porting it into this project's formalism (Definición 1's softmax) is still
the same `~`-level analogy H.13 already declares, not a proof that DPO literally
instantiates Definición 1.

### 4.2 Finette's "cost of failure" maps to $\beta$/$T$ (a design knob), NOT to $\gamma$ — checked against the recurring category error this project's review logs have caught repeatedly

The natural-sounding move is "cost of failure = $\gamma$ (the paper's own coupling/cost
object)." Checked against Definición 3 (`manuscript/paper.md` §3.1): $\gamma=u'(v)$ is
explicitly a property of the **environment's** reaction curve — exogenous, measured, not
chosen. $\beta$ (DPO) and $T$ (Definición 1) are, by contrast, **endogenous** design
parameters, set by whoever configures the training run. So "cost of failure," as it
appears in both the RL-softmax argument (temperature $\tau$) and the DPO argument
($\beta$), is type-matched to $T$/$\beta$, not to $\gamma$. This is the same
endogenous/exogenous distinction that `sources/delta-rule-review-log.md` (§11.3, §12.A2,
and others) caught repeatedly as a recurring failure mode in this general topic area —
flagging it here before it recurs a fourth time. The correct reading: raising the
*design-side* cost-of-failure knob ($\beta$, $\tau^{-1}$) suppresses exploration/learning
on a *fixed* reward gap; it says nothing about the *environment's* exogenous coupling
$\gamma$.

### 4.3 Finette's principle, more broadly, is already this project's own "control dual" passage — confirmed, pre-existing

`manuscript/paper.md` §3.1 already states the general version of Finette's claim inside
this project's own formalism, independent of DPO/RL: "**Conocer la propia libertad
cuesta**: cada sondeo desvía esfuerzo de la persecución para comprar información; es
control dual (Feldbaum, 1960–1961)." Probing to reduce non-identifiability (Observación 2)
has a cost; if that cost (or the downside risk of a bad probe) is too high, the agent
stops probing, and $\gamma$ — the exogenous quantity that actually needs identifying —
stays unmeasured. This is a genuine, independently-arrived-at instance of Finette's
principle already present in the paper, using the paper's own $\gamma$/probing
vocabulary rather than the RL/DPO vocabulary above. Worth noting explicitly: **this** is
the correct home for "cost of failure" when it's about the exogenous $\gamma$
specifically (probing cost), while §4.2 above is the correct home when it's about the
endogenous $\beta$/$T$ knob. Two different, both legitimate, correctly-separated
instances of the same general principle — not the same claim twice.

### 4.4 GRPO's group-relative advantage vs. this project's $S=V\cdot N$ — checked, no rigorous connection found, not forced

Considered whether GRPO's $A_i=(r_i-\mu)/\sigma$ (a within-group z-score) connects to
this project's $S=V\cdot N$ (subjetividad) or to the covariance objects in
`sources/fluctuation-dissipation-linear-response.md`. No type-correct connection found:
GRPO's $\mu,\sigma$ are statistics over a *group of sampled completions* for one prompt
(an empirical batch statistic), whereas $S=V\cdot N$ and the FDR covariance
$\operatorname{Cov}_w(V,C)$ are properties of a *single* attention distribution over
*regions* $C_i$, not over sampled trajectories. Different sample spaces, not the same
object under different names. Not pursued further — flagged and rejected rather than
silently dropped, consistent with this log's discipline elsewhere.

### 4.5 What's missing before any of this could be a paper candidate

Nothing here rises to a candidate for `manuscript/paper.md` yet. §4.1's DPO-saturation
point is the strongest item, but it's an elaboration of an *already-published*,
already-correctly-hedged (`~`) passage (H.13) — there is no gap in H.13 that this fills,
the way §4.5.7's timescale bridge filled a real, stated gap. §4.3 shows Finette's
principle is *already* in the paper independent of this whole external conversation. If
this material goes anywhere, the most honest next step is checking whether H.13's
existing `~` hedge should cite Finette/Eskreis-Winkler-Fishbach as an *independent line
of evidence* for the same structural analogy (business/psychology heuristic converging
with the DPO math) — a citation-strengthening edit, not a new claim — but that is a
judgment call for a future pass, not proposed here.

## 5. References

- Finette, P. *Outlearn* (source of the original heuristic; full bibliographic detail not
  independently verified in this pass — user-provided, treat as secondary until checked).
- Eskreis-Winkler, L. and Fishbach, A. (2022). You think failure is hard? So is learning
  from it. *Perspectives on Psychological Science*, 17(6), 1511–1524.
  doi:10.1177/17456916211059817
- Rafailov, R. et al. (2023). Direct preference optimization: your language model is
  secretly a reward model. *NeurIPS 2023*. arXiv:2305.18290 — already cited in
  `manuscript/paper.md` (§6.2, corrected 2026-08-19, was "Apéndice H.13" — relocated
  there in a later pruning pass; Referencias).
- Shao, Z. et al. (2024). DeepSeekMath: pushing the limits of mathematical reasoning in
  open language models. arXiv:2402.03300 — not yet in `manuscript/paper.md`.
- Festinger, L. (1954). A theory of social comparison processes. *Human Relations*, 7(2),
  117–140. doi:10.1177/001872675400700202 — added §6.4, session continued.
- SDPO: Reinforcement Learning via Self-Distillation (2026). arXiv:2601.20802 — real
  GRPO+self-distillation prior art, checked §6.1 against it.
- Self-Distilled Policy Gradient (2026). arXiv:2606.04036 — same.
- Self-Distilled Agentic Reinforcement Learning (2026). arXiv:2605.15155 — same.

## 6. Follow-up: GRPO as self-distillation, groups as espacio vital, persecution, and the social-science gap (user request, session continued)

Four asks, checked directly against `manuscript/paper.md`, not assumed.

### 6.1 GRPO as self-distillation — real literature found, claim narrowed to match it (double-check pass, session continued)

`manuscript/paper.md` §2.2 (lines 201-210) has a **self-distillation** mechanism: each
player regulates against "una copia lenta de sí mismo (su *teacher* por media móvil
exponencial, $p'_t$ y $E'_t$)," governed by $\lambda',\mu'$. Searched rather than
assumed whether ML literature already connects GRPO to self-distillation — it does, but
**not the way the first draft of this section claimed**. Real 2026 preprints (SDPO,
arXiv:2601.20802; "Self-Distilled Policy Gradient," arXiv:2606.04036; "Self-Distilled
Agentic RL," arXiv:2605.15155) all treat self-distillation as an **added, privileged
teacher signal layered on top of** GRPO — not as a claim that GRPO's own group-mean
baseline *already is* self-distillation. The first draft's claim ("GRPO performs
synchronous self-distillation") overstated this: GRPO's baseline is a plain batch
statistic with no teacher/student asymmetry, no slower-updating copy, no distillation
loss. What survives is narrower and still worth keeping: GRPO's group mean fills the
**same functional slot** (self-referential baseline replacing an external critic) as
§2.2's EMA teacher, without literally being distillation. State it as functional-slot
analogy only (`~`), not as "GRPO performs self-distillation."

**Continued research (session continued): fetched the actual mechanisms, not just
abstracts, and found a cleaner three-way decomposition.** SDPG (arXiv:2606.04036)
states its method explicitly combines *three separate* components: "group-relative
verifier advantages" (this is GRPO, unchanged), "exact full-vocabulary on-policy
self-distillation" (a genuinely new mechanism — the model, conditioned on privileged
feedback, acts as its own teacher for a reverse-KL distillation loss), and "reference-
policy KL regularization" (a $\beta$-weighted penalty against a fixed reference policy).
This is decisive confirmation of §6.1's correction above: **self-distillation is not
GRPO's group-mean baseline at all — it is a third, independent term** these papers add
alongside GRPO's advantage and a KL-to-reference penalty. That third KL-regularization
term is not new to this project: it is structurally identical to DPO's own $\beta$
penalty already connected to $T$ in H.13. So the honest three-way mapping, once properly
separated, is:

| SDPG component | Project analogue | Status |
|---|---|---|
| Group-relative advantage (= GRPO) | Candidate locomotions $b$ compared to reach $p^\star$ (§6.2, corrected) | `~`, this session |
| Self-distillation (self-as-teacher, reverse-KL) | **Filled in (session continued, see below): an instance of `sources/cuadro-comparativo-teorias.md`'s already-promoted "$N$=prior, $b$=posterior" predictive-coding reading of attention.** | `~`, newly connected |
| Reference-policy KL regularization | H.13's $\beta\leftrightarrow T$ analogy (already in the paper, already `~`) | pre-existing |

SDPO (arXiv:2601.20802) independently confirms the same shape: "the current model
conditioned on feedback as a self-teacher" is described as distinct from, and additional
to, the group-relative advantage mechanism. The earlier "GRPO performs self-distillation"
framing conflated the first and second rows of this table; keeping them separate is the
correct, literature-backed reading.

**The middle row, filled in.** `sources/procesamiento-predictivo.md` is a deliberately
degraded stub (2026-07-03 editorial pass) — checked its claim that the substance moved to
`sources/cuadro-comparativo-teorias.md` directly against git history
(`git show ae06e4f:sources/procesamiento-predictivo.md`, the pre-demotion version) rather
than trusting the stub's own note. The claim holds: the raw content (a Bayes/Kalman-filter
framing, $P(A)$ prior, $P(B\mid A)$ likelihood, $P(A\mid B)$ posterior) survives, in
sharper form, as `cuadro-comparativo-teorias.md`'s already-**promoted** (`[AN]`) reading:
"$N$ es el prior/predicción, la afinidad $\langle N,C\rangle$ la verosimilitud, el softmax
la ponderación por precisión, y $b$ el percepto (posterior)" (that file, lines 96-100).

This is exactly the missing piece for SDPG's self-distillation. SDPG's self-teacher is
literally: the model conditioned on privileged feedback computes a better-informed
**posterior** (a $b$ enriched by evidence the unconditioned pass doesn't have), and the
self-distillation loss pulls the unconditioned **prior** ($N$-side prediction, made
without that feedback) toward it — the training-time analogue of the same prior→posterior
cycle this project already formalizes at inference time. The genuine novelty in SDPG,
read through this project's vocabulary: it turns a **one-shot** predictive-coding update
(compute the posterior once, act) into a **training signal** that collapses the
prior/posterior gap into the weights themselves, so future unconditioned passes need less
correction. Scope, stated honestly: this is still `~`, not `⊢` — no proof that this
project's specific $N,b$ construction (softmax over $C_i$) is the same object SDPG's
"full-vocabulary" distillation operates over; the match is at the level of the
prior→posterior *cycle*, not a verified algebraic identity the way, e.g., the delta-rule
cost-identity in `sources/delta-rule-sequence-layers.md` §7.2 is.

**Cross-reference, checked for consistency rather than left implicit**:
`sources/delta-rule-sequence-layers.md` §7.5 separately calls the delta-rule state $S_t$
"approximately Bayesian" (accumulating a posterior *across time*, one experience at a
time — the memory itself as a running filter). This section's claim is different in kind:
SDPG's cycle is *within one training step* (an instantaneous feedback-conditioned
posterior distilled into the prior), not an across-time accumulation. Both legitimately
use "prior/posterior" language for genuinely different objects in this project's
vocabulary (accumulating memory vs. one-shot distillation target) — noted here so the two
don't read as competing claims about the same thing.

### 6.2 Groups as espacio vital — **corrected**: the R-regions identification was a category error, caught against the file's own earlier discipline

Double-check pass found a real bug: this section's original claim ("GRPO's group
$\leftrightarrow$ Definición 1's $R$ regions, type-correct") **contradicts §4.4 above**,
which already correctly rejected the mirror-image of this exact error (GRPO's group
statistics vs. attention statistics over regions $C_i$ are different sample spaces).
Checking Definición 1 directly (paper.md:134-147): the $R$ regions $e_i$ are the
**environment's fixed existing structure** — always-coexisting, attended over
simultaneously, nothing sampled, on the environment side of the coupling. GRPO's group
of $G$ completions is the opposite type: **stochastically sampled action-candidates
generated by the agent's own current policy**, scored after the fact — outputs, on the
agent side, drawn from a distribution. Same surface shape (a finite indexed set with a
score each), different role entirely — exactly the "similar language, different object"
error this project's review logs have caught repeatedly elsewhere. **Retracted**: "group
$\leftrightarrow$ $R$ regions." What's left, correctly scoped: the group is a sample of
the agent's own *possible next moves*, not of espacio vital's content — so "groups as
espacio vital" does not hold even loosely; the group lives conceptually closer to the
conducta/action side ($b$) than to the field ($E$/espacio vital) side of this project's
formalism.

**Corrected positive claim (user's reframing, session continued): groups as candidate
locomotions, not as espacio vital itself — this is the type-correct version.** Checked
directly against paper.md:149-154 (Definición 1's Lewin-term-by-term gloss): "una
tensión es la distancia a un estado-meta $p^\star$... la locomoción es el efecto
acumulado de $b$." $b$ is exactly the object GRPO samples $G$ times per prompt before
committing to one — each sampled completion is a **candidate locomotion**, a candidate
realized $b$, not yet accumulated into the state. GRPO's advantage-weighted update pulls
the policy toward whichever sampled $b$'s scored best — i.e., toward the locomotion that
moved *closest to an implicit estado-meta* $p^\star$ (the verifier/reward target).
This is type-correct where the $R$-regions reading was not: $e_i$ (regions) are
environment-side, never sampled, always coexisting; $b$ (locomotion) is agent-side,
exactly the kind of object that gets sampled, evaluated, and selected among candidates —
GRPO's group is a batch of candidate $b$'s, compared to find the one closest to the
"ideal next state." Espacio vital is the field the locomotion happens *within*; the
group is not that field, it's the *candidate moves* through it — Lewin's own
distinction (field vs. locomotion within the field), not a new one.

One precision that *does* survive independently, found by checking §3.1 directly (line
315-317): "$\gamma>1$ **no está en el espacio vital** —no hay región bloqueada— sino en
el acoplamiento." The paper is explicit that costs/barriers are *not* part of espacio
vital's content — they live in the coupling between agent and environment, one level
removed. This still constrains GRPO's reward variance $\sigma$ correctly even after the
retraction above: $\sigma$ (a cost/risk-like object, closer to Finette's "cost of
failure") is not part of the group's *content* either — it characterizes the *coupling*
between a sampled action and its reward, the same role $\gamma$ plays in this project.
That reading survives independently of whether the group itself is (or isn't) a
discretization of espacio vital, and keeps this section consistent with §4.2's
endogenous/exogenous distinction.

### 6.3 Learning rate on persecution — confirmed, more precisely located than §4.3's general version

§4.3 above already found Finette's principle pre-existing in this paper's §3.1 "control
dual" passage. Checked more precisely: it's not just present in §3.1 generally, it's
tied to the **exact persecution mechanism**, Proposición 2's two-level probing protocol
(line 321-322: "Sondear: aplicar dos niveles de esfuerzo $v_1,v_2$... calcular
$\hat\gamma=1+\Delta\dot s/\Delta v$"). The cost is stated explicitly: "cada sondeo
desvía esfuerzo de la persecución para comprar información" — probing to learn $\gamma$
literally trades pursuit-effort for information, and if that trade is too expensive
(the "cost of failure" of a bad probe, or the pursuit-progress forgone), Finette's
principle predicts the agent stops probing and $\gamma$ stays unidentified — the same
mechanism as Observación 2's non-identifiability, now with an explicit economic
motivation for *why* an agent might rationally choose to stay non-identified rather than
merely being unable to identify. Not a new formal result — a motivating reading of an
already-proven mechanism (Observación 2 + Proposición 2), consistent with §4.3.

### 6.4 The social-science gap — Festinger's Social Comparison Theory, confirmed real, strong fit

Searched rather than assumed: Festinger, L. (1954). A Theory of Social Comparison
Processes. *Human Relations*, 7(2), 117–140. doi:10.1177/001872675400700202 — confirmed
real. Core claim: people evaluate their own standing by comparison to a reference group,
not in absolute terms. GRPO's advantage $A_i=(r_i-\mu)/\sigma$ **is, formally, exactly
this operation** — an individual outcome $r_i$ evaluated relative to a peer group's mean
and spread, not against an absolute external judge (the critic PPO removes). This is a
tighter, more literal match than the network-degree citations already in §1
(Barabási-Albert preferential attachment, "topocracia," Schelling points,
paper.md:100-112) — those are about **structural position in a network** (sociología
computacional, the matrix $E$), whereas Festinger is about **psychological
self-evaluation via a reference group** (closer to psicología computacional, the vector
$p$, but evaluated *relationally* rather than in isolation) — genuinely bridges the two
halves of §1's individuo↔estructura split the paper already declares, rather than
belonging cleanly to either side. Worth being honest about scope: Festinger's theory is
about *how humans feel about their standing*, not a claim that GRPO's training dynamics
are psychologically real for the model — the connection is structural/mathematical
(same formula shape), the same register as H.13's own `~`-hedged analogies, not a claim
that GRPO literally implements human social comparison.

**Sharpened using the §6.2 correction (session continued): the "reference group" being
compared is a group of candidate locomotions, not of peers occupying environment
regions.** Once §6.2 retracted "group = $R$ regions" in favor of "group = candidate
$b$'s, compared to find the one closest to $p^\star$," Festinger's comparison object
becomes precise rather than loose: it is not "this sampled completion vs. other agents"
(a social reading) but "this candidate locomotion vs. the other candidate locomotions
*I myself* generated" — comparison against one's own possible selves/moves, not against
external peers. That is a narrower and more accurate reading of what GRPO actually
does than "social comparison" suggests at face value; the Festinger match is best kept
at the level of the **shared mathematical operation** (individual value evaluated
relative to a same-source group's mean and spread) rather than at the level of "peer
group," which imports a social/external-others connotation Festinger's own theory has
but GRPO's group does not (all $G$ samples come from the same single policy, not from
distinct social agents).

**Prior-art check (double-check pass, session continued): this bridge is genuinely
novel, not literature-confirmed.** Searched specifically for prior work connecting GRPO
to social comparison theory or Festinger — found none, across multiple targeted queries;
existing GRPO surveys describe the mechanism as "intra-group" or "reference-anchored"
comparison without citing social psychology. Status accordingly: an unvetted conjecture
from this session, not a documented result — mark it `~` at most, not treat it as
established just because both formulas independently check out.

**Deepened, with one real refinement and one explicit non-claim.** Later social
comparison literature refines Festinger's basic claim in two ways worth checking against
GRPO specifically, rather than stopping at the 1954 original: (i) comparisons against a
*group average* drive behavior much more reliably than one-on-one comparisons (single
comparisons are empirically weak) — this maps cleanly onto GRPO's requirement of $G>1$
sampled completions rather than a single baseline rollout; (ii) Festinger's own
**similarity hypothesis** (self-evaluation is accurate only when compared against
*similar* others) maps unusually well onto GRPO's specific construction — all $G$
completions are sampled from the *same current policy* for the *same prompt*, i.e.
maximally similar peers by construction. This is arguably the single strongest sub-claim
in this whole section. **Explicit non-claim**: there is no established result in the
social-comparison literature pinning an "optimal" comparison-group size to GRPO's
typical $G\approx4$–$8$ — that specific numerical pairing was checked and would be
forcing a coincidence; not asserted here and should not be asserted later.

## 7. Process note

Followed `.claude/skills/source-integration/SKILL.md`: (1) missing connections checked
against `NUCLEO.md`/sibling sources — none found beyond §4.1–4.4 above; (2) each
candidate placed against an exact paper location (H.13, §3.1) before being called a
connection; (3) creative pass first (§4.1–4.4 as originally drafted), then (4) rigorous
match — §4.2 caught a real category-error risk (cost-of-failure↔$\gamma$) before it
shipped, the same mistake this project's `delta-rule-review-log.md` caught multiple times
in adjacent territory; (5) Coq — **not attempted**, by choice, not oversight: this source
introduces no new project-internal claim needing formal verification (the
sigmoid-saturates-at-the-limit fact is standard analysis, and nothing here reaches
paper-candidate status where the project's "verify before claiming novelty" bar would
apply); (6) `manuscript/paper.md` — **not touched**, per (5)'s finding in §4.5 that
nothing here is yet a real gap-filler, only a possible citation-strengthening edit to an
already-hedged existing passage, left for a future pass if wanted.

**Double-check pass (§6, session continued)**: requested independent Opus research on
§6's four follow-up claims, live web search rather than recalled. Result: one real bug
found and fixed — §6.2's "group $\leftrightarrow$ Definición 1's $R$ regions" directly
contradicted §4.4's own earlier, correct rejection of the mirror-image error; retracted
and replaced with the correct scoping (the group is agent-side sampled action-candidates,
not environment-side fixed structure — it does not belong to espacio vital at all).
§6.1's "GRPO performs self-distillation" was narrowed after finding real 2026 prior art
(SDPO, arXiv:2601.20802, and two others) that treats self-distillation as *added onto*
GRPO, not as something GRPO's own baseline already is. §6.4's Festinger bridge was
confirmed **novel** (no prior art found) — downgraded from "confirmed" to an explicitly
unvetted `~` conjecture, with one genuine refinement kept (the similarity hypothesis,
same-policy-same-prompt sampling) and one numerical temptation explicitly rejected
(group size $G$ has no established link to a psychological "optimal" comparison size).

## 8. Coq verification and a new connection it enables (session continued)

**Coq.** New file `coq/theories/SigmoidSaturationBound.v` (registered in `_CoqProject`),
7 results, all `Qed`, 0 admits, verified via `./coq/check.sh
theories/SigmoidSaturationBound.v`:
- `sigmoid_le_exp`: $\sigma(x)\le e^x$ for **all** real $x$ (proved from
  $1+e^{-x}\ge e^{-x}$), giving `dpo_weight_decays_exponentially`: the DPO gradient
  weight, as a function of the reward gap $g:=r_w-r_l$, is bounded by $e^{-g}$ — an
  **explicit exponential rate**, not just "approaches 0." This is the quantitative
  version of §2's claim, now proved rather than asserted.
- `dpo_weight_never_exactly_zero`: the weight is always strictly positive — DPO's
  gradient never *literally* dies for any finite gap, only decays toward zero, matching
  §2's own "approaches" language exactly rather than overstating it as reaching zero.
- `advantage_shift_invariant`, `advantage_scale_invariant`: GRPO's standardized
  advantage $A_i=(r_i-\mu)/\sigma$ is invariant under a shared affine transform of the
  group's rewards — the formal reason GRPO needs no absolute reward calibration, only
  relative standing within the group. A companion fact for §6's group-comparison
  material, not previously stated precisely.

**"New connection," proposed then adversarially checked and REJECTED (session
continued).** The candidate claim was: GRPO's group-of-$G$ sampling, read through §6.2's
"candidate locomotions" framing, is a control-dual probe in this project's own sense —
the same shape as Proposición 2's two-level effort probe. An independent adversarial
check (Opus, instructed to actively try to break the claim, not confirm it) rejected it
on all three axes it was tested against:

1. **Category**: Proposición 2 identifies a specific *exogenous* unknown ($\gamma=u'(v)$,
   an environment parameter) via a controlled experiment — two genuinely *different*
   effort levels $v_1\neq v_2$, reading a derivative off the finite difference. GRPO's
   $G$ completions are i.i.d. samples from the *same* policy at the *same* prompt (§6.4's
   own "maximally similar peers by construction") — no swept input, no derivative, no
   perturbation. What GRPO computes ($\mu,\sigma$ for standardizing $A_i$) is variance
   reduction for a policy-gradient estimator — a different statistical operation from
   parameter identification. Worse: this re-commits the exact endogenous/exogenous
   confusion §4.2 and §6.2 already corrected once each in this same file — mapping an
   *agent-side* statistic onto an *exogenous* parameter's role.
2. **Necessity**: Proposición 2 is forced by a *proven impossibility* (Observación 2:
   $\gamma$ is non-identifiable at constant effort, full stop). Single-sample policy
   gradient is not impossible in that sense — it's an *unbiased*, merely high-variance
   estimator. Quantitative (noisier) vs. qualitative (impossible without perturbation) is
   not the same gap "control dual" is named for.
3. **Directionality — the decisive failure**: Feldbaum's dual control means deliberately
   *sacrificing* immediate performance to buy information (§3.1: "cada sondeo desvía
   esfuerzo de la persecución"). GRPO sacrifices nothing — all $G$ samples are
   exploitation attempts at the *same* goal, scored after the fact. The $G\times$ cost is
   parallel compute, not forgone task reward; there is no action taken purely for its
   information value. Parallelizing $G$ attempts at one goal is not an
   information-vs-performance trade-off.

**Verdict stands as rejected, not narrowed.** Even a weakened version doesn't survive:
the only remaining resemblance is the generic "sample several things before choosing,"
which §4.4 and §6.2 already separately rejected as surface-shape-only. What *does*
survive from this pass, unaffected by the rejection: the Coq results above (the sigmoid
bound and the advantage-invariance facts are correct and useful independent of this
failed framing), and §6's four earlier claims (checked separately, not implicated by this
one's failure).
