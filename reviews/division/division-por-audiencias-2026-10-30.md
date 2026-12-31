# Splitting the paper by audience: review and plan (2026-10-30)

Branch `paper/refine-for-publication`. Read-only review: no text of `manuscript/paper.md` was
changed. Four independent readers covered (1) every earlier split proposal, (2) the voice of
the first drafts against the current text, (3) the mathematical core and its verification
marks, (4) the section map and the citation graph. The claims that the plan rests on were then
checked against the live files (marked *verified* below).

## 1. Diagnosis

**The paper grew 47 times and changed genre.** The first draft (commit `af11d5a`, 2026-07-02)
had 2,006 words of body, no numbered results and one definition. Its thesis arrived at word 119:
freedom is the margin 1−β of how the environment answers a push, and it is measured by
perturbing, not felt. Today `paper.md` has 105,810 words and 66 numbered results. Appendix K
alone is 37,582 words (35.5%), and Appendix O is a ledger of 8,764 words.

| | First draft | Now |
|---|---|---|
| Abstract | 158 words | 412 words |
| §1 | 166 words, 3 cross-references | §1 + §1.1: 1,634 words, 63 cross-references |
| Words before the freedom definition | 1,443 | about 5,900 |
| Mean sentence | 22.5 words | 45.0 words over the whole paper (807 sentences over 40) |
| Cross-references per paragraph | 0.33 | 3.0 |
| Hedge words | 0 | «lectura» 153, «abierto» 106, «condicional» 55, «conjetura» 24 |

The opening sentences of the abstract and §1, and the conclusion, still carry the first
draft's voice almost verbatim. What breaks the reading is what comes right after them: §1
front-loads every thread (automata, the slow game, Coq marks, a reading map), statements carry
their own disclaimers, and the verification vocabulary (⊢/◐/∅) appears before §2.

**The paper is several papers for several readers, held together by one ledger.** The
citation graph shows it:
- The cellular-automaton thread (Appendices E, F, J, L.3–L.4) is the cleanest cut, with 11
  internal edges and a seam the paper itself declares.
- The slow game (K, L.1–L.2, B, G) is the most self-contained by distinct dependencies, but
  it is 46k words.
- §5, §6, N and O send 379 citations to everything. They are a ledger, not an argument, and
  they are what makes every other cut look expensive. Of the 165 citations from the body into
  K, only 57 come from the argument (§1–§4); 108 come from §5–§6.

**Six earlier split proposals exist and none was executed** (2026-08-31, 09-06 retired the same
day, 09-12 deferred with «log and defer», 09-14 series of four, 10-08 three papers A/B/C, 10-13
options a/b/c). Every one except the 09-06 one split by audience, not by size. They stalled on
the same two things: no one chose the lead paper, and translation was blocked on a frozen text.
This plan resolves the first and works around the second: extracts, not moves.

## 2. The core

Read from Definitions 1–2, the deepest statement that is fully mechanized, with a converse, is
**Proposición 24**:
- the log-partition φ = ln Z of the attention field is a Lyapunov function for the update
  p ← p + ηb;
- the symmetric part of the query–value loop W_qv = W_qW_v decides its sign: negative definite
  gives global asymptotic stability (with an explicit step threshold in discrete time), and
  positive definite means no orbit approaches the equilibrium;
- the converse makes the criterion sharp: uniform stability over admissible regions holds
  **iff** sym(W_qv) ≺ 0;
- the slow copy does not break it.

With **Observación 8** (values equal to keys make the origin an exact repeller on an open set,
radius λ_min(Σ_C)/R_C) and the fluctuation–dissipation identity D_p b = (1/T)·Cov_w(V,C)·W_q, it
says one thing: *iterated attention descends its own free energy exactly when the loop it
closes on itself is dissipative*. Every link is ⊢ in Appendix O.

**Two weak points, both verified against the files:**
1. **Value through the key.** Prop 24 assumes V_i = W_vC_i (paper.md:5185), i.e. the value
   channel factors through the key: ker W_k ⊂ ker W_v in Definición 1's terms. This is a real
   restriction, not notation, and it must be the first hypothesis a reader sees.
2. **Existence is joined in prose.** `proposicion24_i_recursion`
   (coq/theories/FreeEnergyRecursionConverges.v:703) takes the equilibrium as a premise
   (`Hps`). The existence lemma is already proved in the WASM block
   (`o11x_fixed_point_exists`, coq/theories/Observacion11FixedPointExists.v:306), so one file
   that composes the two closes it. This is bounded work.

The original thesis ("freedom is a slope, measured by perturbing") is the paper's soul, but as
a theorem it is elementary (the mean-value theorem) and its threshold γ = 1 depends on units:
the sign flips unless effort and reaction share units. It belongs in the concept essay, where
its strength is the idea, with the unit convention stated as an axiom. It is not the
"bulletproof" paper.

## 3. Proposed series

`paper.md` stays the single source and the full monograph. Each part is an **extract**
written in `manuscript/` with its own numbering, its own loss audit against `paper.md`, and
citations to the other parts by registry id (the procedure of
`reviews/division/plan-division-en-dos-papers-2026-09-12.md` §5).

| Part | Title (working) | Audience, level | Contents | Size |
|---|---|---|---|---|
| **0, the foundational one** | *La atención tiene energía libre* / *Attention Has a Free Energy* | ML and dynamical systems; a strong undergraduate can read it | Def 1–2 (V·N/C), admissibility, fast equilibrium existence, the fluctuation–dissipation identity, **Prop 24 (i)–(iv)**, Obs 8, and Prop 23 as a coda (the −ln Z rule game has no myopic Nash) | 4–6 pages; one theorem, one corollary |
| **1, the concept** | *La libertad no se siente; se mide* | general reader, philosophy, psychology | Lewin, the two freedoms 1−γ and \|λ\|, the probe (Obs 2, Prop 2), Zeno / escalator / Red Queen, the readings of Appendices C, D, H; Part 0 is cited as the mechanism | 6–8k words, first-draft voice |
| **2, automata** | *Los autómatas celulares son atención fría* | complex systems, discrete math, TCS | Prop 1, Prop 21, Cor 6, Obs 16, Appendices E, F, J, L.3–L.4 | 10–15 pages; blockers already listed in PLAN.md |
| **3, the slow game** | *El juego lento de las reglas* | dynamical systems and game theory | Teorema 1, K, L.1–L.2, B, G | must be cut to about 25 pages first; Teorema 1 is ◐ |
| **Companion** | *Estado de la evidencia* | referees, formal verification | Appendix O, Appendix N, §5, §6.4 | stays in the repository and the web, not a paper |

The order is by leverage and risk: 0 first (smallest, fully ⊢, gates the rest), then 1 (the
voice), then 2 (cleanest cut), then 3 (largest, needs Teorema 1 decided).

## 4. Voice rules for the extracts (from the first draft)

1. One claim per sentence; about 22 words on average, never over 40 in the abstract, §1 and the
   conclusion. A qualification goes in the next sentence, not in a parenthesis or a dash.
2. Open each section with a plain question or an image before any symbol.
3. The thesis in one sentence within the first 150 words, with its one number.
4. §1 announces at most three steps.
5. The body holds two definitions and a handful of numbered results; everything else goes to
   an appendix. No ⊢/◐/∅ in the body; one sentence says where verification lives.
6. Scope limits in one «Alcance» section, naming what is not proved without rating what is
   (STYLE_GUIDE §IX-bis).
7. Main claims in bold, as maxims, each backed by the result that proves it.
8. At most one cross-reference per paragraph; none inside a statement.
9. Every modelling choice stated once as a choice («Modelamos la conducta como atención»).

**Recovering the tone must not recover the first draft's errors.** Fourteen of its claims were
later corrected. Among them: the Lewin field is «una identidad, no una analogía» with attention
(now a modelling choice); the slow environment «contra-adapta» (it freezes at every fixed point
of softmax attention with injective W_v); Wolfram's classes «reproducen nuestros regímenes»;
computational irreducibility «es exactamente nuestra no-introspección»; a Wald test of the
composite hypothesis β ≥ 1; and the symbol β itself (now γ). Each goes into the `RETIRED` /
`RESTATEMENTS` guards before any extract is written.

## 5. Action plan

**Priority 0: decisions only the author can make**
- Confirm Part 0's core (Prop 24) as the foundational paper, or choose the freedom-as-slope
  thesis instead, knowing its theorem is elementary and its threshold depends on units.
- Language: English for 0 and 2 (their venues are English), Spanish for 1? `GLOSSARY-en.md`
  already exists; no English text does.
- Confirm "extract, never move": `paper.md` stays whole.

**Priority 1: Part 0, to bulletproof**
1. Coq: one file composing `o11x_fixed_point_exists` with `proposicion24_i_recursion`, so that
   existence and convergence are one theorem with no premise on the equilibrium. Check under
   `check.sh` (flattening name clashes are the known risk).
2. Decide the value-through-key hypothesis: state it as Definition-level («the value reads the
   key»), and prove the counterexample that shows ln Z is not Lyapunov without it, inside the
   file (CLAUDE.md: the counterexample goes in the file).
3. Literature, with real DOIs: modern Hopfield networks (Ramsauer et al. 2020), energy
   transformers, and attention as gradient flow. The novelty must rest on the **iff**, the
   explicit discrete threshold and the open repeller set, not on «softmax is the gradient of
   log-sum-exp».
4. Write `manuscript/fundacional.md` in the voice rules, 4–6 pages; loss audit against
   `paper.md`; an independent newcomer read; a hostile-referee read.

**Priority 1: guards before any extract**
5. Add the fourteen corrected first-draft claims to `RETIRED` / `RESTATEMENTS`, checked against
   the first draft so the guard is shown to fire.
6. A per-extract readability guard (sentence length, cross-references per paragraph, words to
   the thesis), extending `tests/test_paper_readability.py` rather than writing a new one.

**Priority 2: the rest of the series**
7. Part 1 in the first-draft voice, citing Part 0 for the mechanism.
8. Part 2 from the PLAN.md priority note; its blockers are listed there.
9. Part 3 waits for a decision on Teorema 1's status and a cut of K to about 25 pages.
10. In `paper.md` itself: move ⊢/◐/∅ and the reading map out of §1.1 into Appendix O / the
    reading guide, so the monograph also opens in the first-draft voice. This touches the
    paper and needs sign-off.
