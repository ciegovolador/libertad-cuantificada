# Editorial report: the series «Libertad cuantificada y reglas de autómatas» (2026-10-30)

Method: `.claude/skills/editorial-review/SKILL.md`. Scope: every proposal in this folder,
re-read as a publishing house would, and the 2026-10-30 split plan re-run under one fixed
constraint from the author: **the work's title is «Libertad cuantificada y reglas de
autómatas», and it is not negotiable**. It is already the title of `manuscript/paper.md`
(line 2), `README.md`, `coq/README.md` and the citation entry.

Inputs: an independent acquisitions-editor read of the whole folder, a web check of prior art
with identifiers, and my own checks against the live files. **[V]** = checked in the files or
at a verified identifier; **[J]** = editorial judgement. Nothing in `paper.md` was edited.

## 1. The finding that changes the plan

**The plan of earlier today orphans both halves of the title.** Its foundational piece,
*La atención tiene energía libre* (Proposición 24), is about neither quantified freedom nor
automaton rules, and it cannot reach the automata at all:

- **[V]** Proposición 24 requires admissible keys, 0 ∈ int conv{C_i} with affine span
  (paper.md:5182–5183). Proposición 1's keys are one-hot (paper.md:377): their hull is the
  simplex, which does not contain the origin.
- **[V]** It requires values that factor through the key, V_i = W_vC_i (paper.md:5184). On cube
  keys that is a rule of Fourier degree 1, so Rule 90, the Game of Life and every rule
  Corolario 6 speaks about are excluded. Observación 16 holds precisely for values «sin
  atadura a C» (paper.md:5452).
- **[V]** Definición 1 updates by residual, p ← p + ηb (fixed points: b = 0). Proposición 1
  updates by replacement, p ← b (fixed points: b = p). The paper calls the residual «la
  versión suave» of the replacement (paper.md:2360–2361); that is not accurate. The family that
  does interpolate, p ← p + α(b − p), the paper itself keeps as «una alternativa paralela, no
  un reemplazo» (paper.md:4223–4232).

So «one computation, two limits» is true **of the read b(T)** and false **of the dynamics**.
Any piece under this title must name b(T) as the shared object and name the two wirings
separately.

Every earlier proposal fails the title too [V, folder]: the 2026-09-12 plan and the 2026-10-08
A/B/C split drop «libertad» (plan-division:58 replaces it with «dos márgenes de estabilidad»);
the 2026-09-14 series keeps both halves in four papers that never meet.

## 2. The foundational piece that earns the title

**«Empujar una regla»** (*Pushing a Rule*). One object both halves share: a single attention
read on cube keys {±1}ⁿ/√n, with an arbitrary automaton rule as the value.

- **Thesis, one sentence:** what a rule lets you do shows only when you push it, and for
  attention the response to a push is exactly the rule's discrete derivative, smoothed by the
  noise operator, whose spectrum decides which rules survive the heat.
- **Shelf.** Reader: a physicist or computer scientist who knows softmax and cellular automata,
  not Boolean analysis. House: *Physical Review E*; second choice *Artificial Life*. Promise:
  the reader can compute, for any automaton rule, what a soft attention head does to it and
  which of its moves survive. Comps: Turing 1950 for register; Gilpin, *Phys. Rev. E* 100,
  032402 (2019), doi:10.1103/PhysRevE.100.032402, as the prior exact reduction (already cited at
  paper.md:388); O'Donnell, *Analysis of Boolean Functions* (Cambridge, 2014; arXiv:2105.10386)
  for the operator.
- **Results it needs, each ⊢ in Apéndice O [V]:**
  1. the temperature-zero limit recovers the automaton: Proposición 1, stated on cube keys via
     Proposición 16 (any family of distinct unit vectors suffices);
  2. temperature T is the noise operator T_ρ, ρ = tanh(1/(nT)): Proposición 21(i), general n;
  3. the response to a push: Observación 9 (fluctuation–dissipation, D_pb = (1/T)·Cov·W_q)
     with Observación 16, Cov_l = (1−ρ²)/(ρ√n)·(D_l b)(i*) (paper.md:5455–5462);
  4. constant effort shows the level, not the slope: Observación 2 and Proposición 2;
  5. which rules survive: Proposición 21(ii) and Corolario 6 (credited to Weinberger–Shayevitz).
- **What is missing, all bounded:** three composition files in Coq (the cube-key limit with
  Proposición 21; Observación 9 with Observación 16 as "response = smoothed derivative"), and
  one new lemma [J]: on the cube, flipping one bit **is** the two-level probe, and the
  mean-value bias of Proposición 2 vanishes because each coordinate has two points. It also
  removes the units objection: on ±1 the threshold is dimensionless.
- **Scope, stated once:** continuation-freedom |λ| stays out, because the replacement dynamics
  has no spectral result. That is the honest boundary of the piece.
- **Novelty [V, prior-art check]:** no published paper links softmax attention to the
  Bonami–Beckner noise operator; the identity is one line (the Ising factorization
  e^{βxy} ∝ 1 + tanh(β)xy), so the claim is the **bridge** and what it imports
  (hypercontractivity, Kahn–Kalai–Linial, Friedgut) into which rules a head can implement, not
  the identity. Risk: low to medium.
- **Verdict [J]: sign**, conditional on the four bounded items and on the prior-art paragraph.

## 3. The series under the Incerto test

Each volume stands alone, restates Definición 1, and approaches the same idea from a new side.
The umbrella title names the series, the monograph and the Spanish book.

| # | Volume | Reader / house | Language | Status |
|---|---|---|---|---|
| 1 | *Empujar una regla* / *Pushing a Rule* | physics and complex systems; *Phys. Rev. E*, then *Artificial Life* | English first | four bounded items (§2) |
| 2 | *Libertad cuantificada y reglas de autómatas* — the book (working subtitle *La libertad no se siente; se mide*) | curious general reader; Siglo XXI, *Ciencia que ladra* (dir. Diego Golombek; Paenza's *Matemática… ¿Estás ahí?*, 2005, is the comp), then Planeta | Spanish, rioplatense | the Game of Life and the push experiment, computed in front of the reader |
| 3 | *La atención tiene energía libre* / *Attention Has a Free Energy* (Proposiciones 24–25) | ML theory; TMLR or *Neural Computation* | English | Coq composition of existence with convergence; positioning (§4) |
| 4 | *El juego lento de las reglas* (Teorema 1) | specialists; Springer monograph or lecture notes | English or Spanish | waits for Teorema 1 (◐) |
| — | The evidence ledger (Apéndices O and N) | referees | web and repository | stays a companion |

`paper.md` stays the single source and the full monograph under the same title. Each volume is
an extract (production rules: the skill, §7).

## 4. Outsider desk: the five ways this gets dismissed

1. **«It is a renaming»** — the central objection to Wolfram's *A New Kind of Science*
   (Kadanoff, *Physics Today* 55(7), 2002, arXiv:nlin/0205068: no new calculations, no new
   analytic theory; Shalizi, *Bactra Review* 132: priority claimed for known ideas, weak
   citation). Here: Proposición 1 has the form of Gilpin's reduction, temperature → hard
   attention is Yang, Strobl, Chiang and Angluin (arXiv:2412.09925), Corolario 6 is
   Weinberger–Shayevitz (arXiv:1801.04103). **Prescription:** volume 1 claims only the bridge
   and the composition, and cites all of them in its first paragraph.
2. **Volume 3's Lyapunov function is known.** log-sum-exp as the energy of attention is Ramsauer
   et al. (arXiv:2008.02217), who already factor values through keys; a sign dichotomy on the
   value matrix is Geshkovski, Letrouit, Polyanskiy and Rigollet (arXiv:2312.10794; NeurIPS 2023,
   arXiv:2305.05465) for self-attention among tokens. **Prescription:** claim the sharp part only:
   one query against fixed external keys, additive update, and sym(W_qW_v) ≺ 0 **iff** uniform
   global stability over admissible keys, with the explicit discrete step. Risk: medium.
3. **A manifesto register.** §1 joins psychology, sociology, network science and the
   agency–structure debate in one paragraph (paper.md:140–146). **Prescription:** that material
   lives in volume 2, as a reading; the papers write «Modelamos…».
4. **A self-demoting front.** The subtitle reads «resultados locales y condicionales»
   (paper.md:3), the abstract's «Qué es nuevo» leads with an open problem (paper.md:37–43), the
   ⊢/◐/∅ ledger appears before §2 (paper.md:101, and the table at 170–186), and the author line is «Proyecto libertad»
   (paper.md:4). **Prescription:** extracts drop the subtitle, gather limits in one «Alcance»,
   name the Coq ledger once as the credential, and carry a real author name.
5. **The threads share no instance.** Prop 1 beside Prop 24: different updates, disjoint keys,
   a value hypothesis that excludes most rules (§1). **Prescription:** name b(T) and the two
   wirings, never claim one dynamics with two limits, and correct «la versión suave».

## 5. Proposals in this folder, as a list editor reads them

| Proposal | Shelf | Both halves of the title |
|---|---|---|
| 2026-09-12, two English papers | yes (Dynamic Games and Applications / J. Nonlinear Sci.; Physica D / Artificial Life) | no, «libertad» dropped |
| 2026-09-14, four papers | only P4 has a shelf; P1 (math psychology buys data) and P3 («negatives plus a conditional theorem») have none | both, never meeting |
| 2026-10-08, A/B/C | A yes; B no (a Nature research paper needs a real measurement, which C3 says the repo lacks); C thin (overlaps Weinberger–Shayevitz) | no |
| 2026-10-13, options | not a proposal; only option (c) aims at the title | — |
| 2026-10-30, by audience | parts 0–2 have shelves; part 0 the wrong one for this title | no; superseded by §2–§3 here |

## 6. Punch list

Highest priority first. Items marked **(decisión del autor)** need the author's decision.

1. **(decisión del autor)** Confirm the series of §3 with *Empujar una regla* as the foundational volume.
2. **(decisión del autor)** The book series name: `DESIGN.md:7` still says «Libertad cuantificada y zapatos de
   goma». Align it with the fixed title, or keep «zapatos de goma» as the book's own subtitle.
3. Coq: the three composition files and the exact-probe lemma for volume 1, each under
   `check.sh` in the browser block.
4. **(decisión del autor)** In `paper.md`: correct «la versión suave» (paper.md:2360) to the two named wirings.
   This is a correction, not a cut; it needs sign-off because it edits the monograph.
5. Guards before any extract: the fourteen corrected first-draft claims in `RETIRED` /
   `RESTATEMENTS`, and a guard that no piece claims one dynamics with two temperature limits.
6. Write volume 1 in `manuscript/` under the voice rules, with the prior-art paragraph first;
   then an independent newcomer read and a hostile-referee read.
7. Volume 3: the Coq composition of existence with convergence, and the sharpened novelty claim.
8. **(decisión del autor)** The monograph's front (subtitle, author line, ledger before §2) — the author's call;
   the extracts follow §4.4 regardless.

## 7. Status the same day, after the fixes

Each item was checked against Definiciones 1–2 before it was edited.

- **Item 3, done.** `coq/theories/EmpujarUnaRegla.v`, 27 `Qed`, native `coqc` and `check.sh`
  exit 0. On cube keys, E_a[χ_U] = ∏_{l∈U} tanh(t·a_l) for every real query (`eur_fwE`). The
  push response is t·Cov(φ, x_l), which is fluctuation–dissipation in this family
  (`empujar_una_regla`). Joined with Observación 16 at the vertices, it is
  t(1−ρ²)(T_ρD_lφ)(a) (`empujar_una_regla_en_el_cubo`). The one-bit flip measures it exactly,
  at every query: tanh t · ∂_l b = t(1 − tanh²(t·a_l)) · ½[b(a^{l→1}) − b(a^{l→−1})]. The
  witness is two-bit parity, a degree-2 rule that Proposición 24 excludes, and its response is
  not zero. All of it concerns the read b, not the wiring.
- **Item 4, done.** paper.md Apéndice F now names the two wirings of the one read b(T), and points
  to K.3's damped family p + α(b − p) at α = 1 as the one that contains replacement.
  `sources/regla-forma-el-puente-ca.md` carried the same sentence and is corrected too.
- **Item 5, done.** `tests/test_corrected_claims_stay_corrected.py` checks ten corrected claims.
  It covers the paper and every new extract in `manuscript/`. Each pattern was shown to fire on
  the text it came from: 1 hit on the pre-fix paper, and 4, 6 and 6 hits on the three early drafts.
- **Item 7, done.** `coq/theories/Proposicion24Closed.v`: existence and convergence are one
  theorem. It asks for both halves of «W_q invertible» and derives the remaining bounds
  (Frobenius, key truncation).
- **Still the author's decisions**, unchanged: items 1 and 2 (the series and the book's name in
  `DESIGN.md`) and item 8 (the monograph's front matter). Item 6, writing volume 1, waits on
  item 1.
- **Decided by the author, same day:** the work's title is «Libertad cuantificada y reglas de
  autómatas», with no subtitle and no author line for now. Applied to `paper.md`'s front matter,
  README (heading and BibTeX), `CITATION.cff`'s title, the landing page and living-paper
  descriptions, and the byline of the three builders, which now omits an absent author instead
  of printing «· fecha». `DESIGN.md` names the book series by the same title. Pinned by
  `tests/test_front_door_docs.py::test_the_work_has_its_fixed_title_and_no_subtitle`.
