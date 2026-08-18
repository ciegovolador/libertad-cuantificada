# TODOs

## 2026-08-09: SESSION HANDOFF — tracking theorem/reviews shipped, H.10/K.9/Apéndice B extensions shipped, vectorized-γ exploration open

**Full account: `sources/SNAPSHOT-2026-08-09-session-handoff.md` — read that file first,
it has everything.** Short version: commits `7de8407` and `85ee47e` (pushed to
`origin/experiment/virtud-satiation-conditions-as-capabilities`) shipped the K.14 tracking
theorem, responses to two independent reviews, a new H.10 bisimulation corollary, a K.9
matrix generalization of Proposición 7, and κ₀ as a 4th scale in Apéndice B. A full
vectorization of γ was derived, corrected twice, and connected to three pre-existing
instances of the same principle (K.11, Apéndice C) — deliberately **not** integrated into
the paper, kept in `sources/rango-generacion-bisimulacion-entre-reglas-y-gamma.md` pending
a scope decision. One concrete, well-scoped open question falls out of it: whether
$\mathrm{Cov}_w(V,C)$'s antisymmetric part is nonzero in the free field (§5 of the
snapshot file has the exact framing).

## 2026-07-31: linear-reading restructure of manuscript/paper.md — DONE, not committed

**Full account: `reviews/linear-reading-restructure-2026-07-31.md`.** All 13 items from
the Opus structural audit are complete: prose trims, relocations to `sources/` (with a
STYLE_GUIDE §VIII violation found and fixed along the way — don't cite `sources/*.md`
paths in the body), and the big one — folding §4.5.7/§4.5.7bis into Apéndice K.2/K.3 as a
merge (not a renumber), retiring the last `bis` suffix with zero cascading renumbering.
**Not committed yet** — sits in the working tree on top of the three earlier commits
(`d32c870`, `10a3d35`, `0515e5e`). Next step is a `git add`/commit decision, not more
editing, unless a fresh read finds something new (STYLE_GUIDE §XIV: a just-finished pass
is not proof the document is clean).

## 2026-07-14: project-wide cleanup (ghost dir, unused imports, CI, NUCLEO, Coq register)

- **Ghost directory `coq/tests/`** — removed malformed tree entry `ThreeReadingTests.v\n<parameter`,
  staged for deletion.
- **`PursuitTests.v` Admitted** — replaced with proper proof of `derivable_pt` for affine function.
- **`_CoqProject`** — added `PriceAttention.v` and `RedQueenIndependence.v`.
- **`build_coq_web.py` STANDALONE** — added `PriceAttention.v` and `RedQueenIndependence.v`.
- **Unused imports/variables** — fixed 6 ruff warnings across 4 analysis files.
- **CI** — added Coq 8.18, replaced deprecated `@v1`→`@v2`, added Python lint job.
- **`NUCLEO.md`** — added §14 entry for gaps-demostrados and Coq verification.
- **`TODOS.md`** — updated.
- **Rename:** `WorkbenchGaps.v` → `RedQueenIndependence.v`, `workbench-gaps.md` → `gaps-demostrados.md`.

## New thread, next session: J.11 candidate (Orban 2026) + social digital twins + implementation search

**What:** User wants to continue the Apéndice J bridge-building thread (J.1–J.10 now
in the paper) with: (a) David Orban, "Civilizational Metamaterials: Engineering
Coordination Under Capability Gradients and Structural Turbulence," arXiv:2606.00235
(verified real, accepted AGI-26/Springer LNAI) — user described it as reaching "the
same formula from a different place, more focused on implementation." **Verified via
abstract only, not the full paper**: Orban's core result is
$R_{\text{eff}}=\beta(1-\rho)(1-\tau)(1-\gamma\rho\tau)$ with threshold $R_{\text{eff}}=1$
separating self-healing from self-destabilizing institutional dynamics — same
qualitative pattern (threshold-at-1 phase transition) as J.6/J.7's existing precedents
(Theocharis 1960, Lotka-Volterra), NOT literally the same formula as $(V\cdot N)/C$.
Honest framing if pursued: a new J.11 in the "precedent, not identification" register
of J.6/J.7, not a stronger claim. (b) Social digital twins as an implementation
domain — real research area confirmed (e.g. MDPI "Integrating Social Dimensions into
Urban Digital Twins"), not yet connected to anything in this paper. (c) User also
asked to "look for other cases" (more independent-discovery precedents) — not started.

**Why not done tonight:** this session already ran five independent rigor rounds on
the V·N/Levenshtein/Kalman thread (four found real errors, all fixed, final commit
`442a67c`). Starting a sixth deep thread on a paper only read at the abstract level,
this late, risks the same overclaim-then-correct cycle with less budget left to catch
it. Better to start fresh next session with full attention on reading Orban's actual
derivation before claiming any structural connection.

**Depends on / blocked by:** reading arXiv:2606.00235 in full (PDF/HTML, not just
abstract) before drafting anything — same "verify before claiming" discipline the
Kalman/Levenshtein thread needed.

**More leads found (2026-07-13, verified by search, not read in full):**
- **Social digital twins — implementation domain, not a formula-precedent.** "Integrating
  Social Dimensions into Urban Digital Twins: A Review and Proposed Framework for Social
  Digital Twins," MDPI, Feb 2025 (review/framework paper — a place to *apply* S/C, not a
  matching derivation). "Towards an LLM-Powered Social Digital Twinning Platform,"
  Springer — LLM agents simulating coupled social systems, structurally close to this
  paper's coupled-two-player setup; could be a concrete implementation target. "Agentic
  Digital Twins: A Taxonomy of Capabilities for Understanding Possible Futures,"
  arXiv:2601.18799 — capability-gradient taxonomy, same genre as Orban's framing.
- **Strongest "other case" found: $R_0$ in epidemiology.** The basic reproduction number
  is literally the dominant eigenvalue of the next-generation operator, with threshold
  $R_0=1$ separating stable (disease-free equilibrium) from unstable — structurally
  identical to this paper's own $\rho(J)\gtrless1$ criterion (Apéndice B/Proposición 4).
  Arguably cleaner and more famous than Theocharis (J.6) or Lotka-Volterra (J.7), same
  "precedent, not identification" register. Candidate for J.12, or folded alongside J.6/
  J.7 as a third precedent for the same threshold-at-1 pattern. Not read in full/formalized
  — needs the exact next-generation-operator construction verified before drafting.

## Demonstrability pass — CLOSED for now (2026-07-12, commit `6ab4d00`)

## NEGATIVE RESULT: "optionalidad" metric does not support J.8's combine-rules claim (2026-07-12)

**What was tested:** J.8 claims combining simpler building-block tokens (here: two
elementary Wolfram CA rules) should increase combinatorial complexity/optionality. The
uncommitted ac-lab AC1D "combinar con Regla B" feature added an "optionalidad" readout
(count of distinct rows visited) meant to visualize this. Ran a standalone probe (not
via Fable — its session hit a rate limit mid-task) reimplementing the same step function
and metric outside the repo, comparing rule-alone vs. rule-combined runs across 6 rule
pairs (90+30, 110+150, 128+90, 30+110, 150+90, 110+30), width 81, 200 generations,
alternating period k∈{4,8}.

**Result — does NOT support the claim, and one case actively contradicts it:**
```
      pair  alone A  alone B  combined(k=4)  combined(k=8)
  90+30        201      201            201            201
 110+150       201      201            201            201
 128+90          2      201              2              2
  30+110       201      201            201            201
 150+90        201      201            201            201
 110+30        201      201            201            201
```
For every chaotic/Class-3-4 rule pair, "distinct rows visited" saturates at
generations+1 (201) whether alone or combined — the metric doesn't discriminate at all
in that regime, because almost every row differs from every prior row regardless of
rule. In the one case where it does discriminate (rule 128, which converges to empty),
combining with rule 90 did NOT raise optionality — it stayed locked at 2, same as rule
128 alone. A degenerate rule combined with a complex one just wins; complexity did not
emerge from the combination.

**Why, and what NOT to do next:** "count of distinct rows visited" is too weak an
operationalization of J.8's claim — it's closer to a saturating novelty counter than a
combinatorial-complexity measure. It does NOT mean J.8's underlying claim is false; it
means this particular empirical test of it was uninformative-to-negative. Do NOT cite
this experiment as support for J.8 in the paper. Do NOT quietly re-run more rule pairs
hoping for a better result (that's the exact overclaim-then-walk-back pattern this
session already had to correct twice via referee passes) — if this gets revisited, it
needs a genuinely different metric (something closer to Kolmogorov complexity of the
row-sequence, or an actual computation of the empowerment integral $\mathfrak E$ from
Apéndice G, not a distinct-states counter) before trying again.

**Status of the uncommitted ac-lab feature:** the "combinar con Regla B" mechanic and
readouts are still sitting uncommitted in `analysis/build_ac_lab.py` /
`artifacts/web/ac-lab.html`. Given this negative result, the "optionalidad" framing in
that readout's caption is now known to be empirically unsupported — needs a decision
(fix the caption to not claim what the probe just disproved, or revert the feature)
before committing. Ask the user.

## Demonstrability pass — CLOSED for now (2026-07-12, commit `6ab4d00`)

Second Fable review rated every J.8/J.9 claim 1–5 on provability. Promoted the two
that hit 4–5 (J.8's ECI/rho correction, J.9's 1D Levenshtein metric + Prop 14
corollary) to real Lema/Proposición with proofs. Everything else in J.8/J.9 (product
space as formal instance of $E$, Theocharis threshold in product-space dynamics, the
Johari taxonomy, the unknown-unknown blind-spot bound) rated 1/5 — genuinely needs new
machinery (environment-class axioms, a dynamic product-space model, an agent
estimation model) this paper doesn't have. Left as explicitly-labeled conjecture/
taxonomy, not further pushed — pushing those without the missing machinery would be
manufacturing false rigor, which the review explicitly warned against.

## Referee report — CLOSED (2026-07-12)

Fable's referee review of J.8/J.9/§4.5 is fully resolved: must-fix items in `b149998`,
remaining should-fix/nitpicks in `2f3628a`. Nothing outstanding from that pass.

## THREE NEW LABS REQUESTED (2026-07-12, out of tokens — not built, spec only)

User asked for four things in one message; only the smallest (ac-lab rework, done,
`ad01a90`) fit in the remaining budget. The other three are new `build_*_lab.py` files
— each is a real multi-hundred-line addition (HTML+CSS+JS, `nav_map.py` route entry,
`build_portada.py`/`build_all.sh`/`tests/test_nav.py` updates, same pattern as
`build_sc_lab.py`). Do NOT half-build these — scope each properly next session.

**1. Levenshtein + economic complexity lab, "from a token perspective."** User's own
words. Likely: a lab where the reader edits a sequence of "tokens" (not a 2D board)
and sees live Levenshtein distance to a comparison sequence, plus an economic-complexity-
style diversity×ubiquity score if multiple "capability" sequences are shown side by
side (product-space intuition, J.8). Needs a clarifying question before building: what
counts as a "token" here — literal AC cell states, or something more abstract (skills/
capabilities)? Ground in Apéndice J.8/J.9.

**2. Attention/transformer lab (encoder-decoder).** Paper already has the exact
formalism needed — Definición 1 (Q/K/V, softmax attention) and Observación 1
("la conducta es atención") are already worked out in `campo-lab.html`. This new lab
would go further: show an actual encoder-decoder pair (two attention blocks) rather
than campo-lab's single self-attention step, visualizing query/key/value flow between
a "encoder" sequence and a "decoder" sequence. Natural home in the nav route: right
after campo-lab (which already ends with a pointer to §2.1's attention identity) or
as a deeper dive linked FROM campo-lab rather than a new rail stop — ask the user
which.

**3. Shannon information-theory lab, "similar to the cited paper."** Need to find out
WHICH cited paper the user means — check `manuscript/paper.md`'s references for
Shannon-adjacent citations (Jaynes 1957 "Information theory and statistical mechanics"
is already in the reference list, #34/similar) before assuming. §2.1's entropy
H(w) (already surfaced in campo-lab's readout, "Atención repartida (H)") is the
existing formal hook — clarify with the user whether this new lab should visualize
H(w) more deeply (channel capacity, source coding) or something else entirely.

**Before building any of the three:** ask the user (a) what "token" means for #1,
(b) placement/nav-rail question for #2, (c) which paper #3 refers to. Don't guess and
build — these are meaty enough that a wrong guess wastes a full session.

## SESSION HANDOFF — CLOSED (2026-07-12, all commits landed by 2026-07-13)

**Where things stand:** the "conceptual root gaps" the user flagged turned out to be
about `manuscript/paper.md`'s own foundational framing, not the web layer. Substantial
progress was made — see below — but this thread is NOT finished. Pick up here.

**What got done this session, in order:**
1. campo-lab's first-5-seconds orientation gap — **fixed** (rewrote `.eli5`, added
   "empezá acá" note above canvas, both in `analysis/build_campo_lab.py`, committed
   in `de9d0d0`).
2. campo-lab's raw underscore notation (`α_i`, `W_q=W_k=I`) — **fixed**, wrapped in
   `<sub>` tags, matches site convention (also in `de9d0d0`).
3. User's core insight: *Levenshtein distance* and *economic complexity* (Hidalgo/
   Hausmann) should be fundamental to the paper, framed as "V·N is available/missing
   tokens." Clarified through discussion into a precise mapping — **drafted into
   `manuscript/paper.md` Apéndice J as J.8 and J.9** (not yet committed — see
   uncommitted changes below):
   - **J.8**: economic complexity (ECI, product space — Hausmann & Hidalgo 2009,
     Hidalgo et al. 2007) as the empirical grounding for $C$ (sustrato), extending
     the network-science citations already in §1 (Barabási-Albert, Hidalgo via
     Borondo et al. 2014).
   - **J.9**: Levenshtein edit distance as the concrete candidate for TWO existing
     open problems — I.1's "métrica de bisimulación tipo Kantorovich" at $T>0$, and
     I.4's reachability-of-a-goal-state question. Also reframes $S=V\cdot N$ via the
     Johari-window 2×2 (known/unknown × known/unknown): $V,N$ = the known-side cells
     (agent's own *perception*); $C$ = **unknown-known** (the real substrate/hardware,
     only accessible through $S$'s perception of it — surfaces $\hat C$ vs $C$ as a
     formalizable gap); the environment $E$ = **unknown-unknown** (true blind-spot
     risk, tied to §2.2's auto-destilación $\lambda',\mu'$ — explains why Reina Roja
     can blindside even a correctly-measuring agent).
   - **Critical correction mid-session** (user caught this, don't re-lose it): the
     lab can freely posit a "forma objetivo" $C'$ as a pedagogical device, but the
     THEORY must never posit $C'$ as externally given — that's metaphysics/third-party
     design, exactly what Definición 6 avoids by classifying destinos from the
     orbit's own behavior. J.9 now opens with an explicit warning, renames the
     comparison object $C'\to\tilde C$ throughout (a *measurement tool*, never a
     postulated goal), and states the real claim: the only theory-legitimate question
     is whether the orbit reaches Definición 6's **atractor-fijo** destino at all —
     not whether it hits a prescribed $\tilde C$ (that stronger question is what I.4
     already leaves open). 5 new references added (Hausmann & Hidalgo 2009, Hidalgo
     et al. 2007, Levenshtein 1966, Luft & Ingham 1955, Rumsfeld 2002), ref list
     renumbered 1–83.
4. `ac-lab.html` (Juego de la Vida tab) — **implemented and committed as
   uncommitted work** (see below): added the Gosper Glider Gun preset (36 cells,
   the canonical "rule that keeps generating shapes forever") and a "forma objetivo"
   mechanic — pick a target shape, it's drawn as a wichí outline (not alive cells),
   live Hamming-distance readout, explicitly captioned as the computable case of
   J.9's Levenshtein proposal, with a disclaimer matching the metaphysics fix above
   ("el tablero no 'sabe' que existe ni la busca").

**Update (same day, later):** all of the above is now committed (`de9d0d0`, `9b28302`,
`00c8126`, `7f5fd66`). `sc-lab.html` Scene 4 also got the forma-objetivo + Hamming
readout (`7f5fd66`) — the "already developed labs, plural" request is now satisfied
for both ac-lab (2D/Conway) and sc-lab (1D). **User clarified the still-open thread is
specifically the PAPER's conceptual/theoretical writing, not more lab code** — the labs
are considered done for now. Next session should stay in `manuscript/paper.md` itself.

**Update (same day, later still):** "rules that change shape" resolved and landed —
§4.5 now opens with a bridge paragraph connecting el juego lento de reglas to Lewin's
locomoción/espacio vital from §2.1 (commit `348251e`): the rule-space walk is a
second-order recorrido through possible shapes of the espacio vital, Definición 6's six
destinos apply one level up, ties to J.9's $\tilde C$ (measurement candidate, never a
goal). No new theorem — just made an existing connection explicit, per user's direction.

**Not yet done / open threads for next session (paper-focused):**
- J.8/J.9 (and now the §4.5 bridge paragraph) are drafted but the user hasn't done a
  full read-through of the actual written prose yet (only discussed the concepts live).
  Good next step: read `manuscript/paper.md`'s Apéndice J.8/J.9 and the new §4.5 opening
  paragraph together and sanity-check tone/accuracy.
- J.8/J.9 are still "propuesta, no desarrollada" by design (matches J.1–J.7's own
  epistemic status) — but the user hasn't done a final read-through of the drafted
  paper prose itself (only reviewed the *concepts* via chat, not the actual written
  paragraphs). Worth a read-aloud/review pass before considering this settled.
- The original placeholder below (superseded by this entry, kept for history) never
  got more specific than what's captured above — if the user has MORE conceptual
  gaps beyond J.8/J.9, those are still uncaptured.

**Depends on / blocked by:** nothing technical — just needs the user's continued
attention next session.

## Add ELI5 onboarding to mapa-conceptual.html and tabla-periodica.html — **DONE (2026-07-13)**

**What:** Same treatment as the 6 interactive labs (`/qa`, 2026-07-11,
commit `badff43`) — a one-sentence, jargon-free callout before the existing
technical intro paragraph.

**Done:** Both pages already had `.eli5` callouts — verified complete.

## Paper→lab chips + toolbar target="_blank" fix — **DONE (2026-07-13)**

**What:** "▶ probalo en el lab" chips post-heading in the paper (§2, §3,
§4.1, §4.5, Ap. H, Ap. I), generated from `analysis/nav_map.py`'s route
data — not hand-written into `paper.md`. Also remove `target="_blank"` from
the paper's own toolbar (`build_web.py:424-433`) so navigating to a lab
doesn't spawn a new tab and disable the back button, except for the PDF link.

**Done:** `build_web.py` injects chips via `inject_paper_lab_chips()`; toolbar
`target="_blank"` removed from lab links (kept only for PDF). Verified 12
chips injected, only PDF link opens in new tab.

## Mapa/tabla cross-links to labs + extend nav rail to 9 dots — **PENDING**

**What:** Cross-link each demonstrated cell in `tabla-periodica.html` and
each node in `mapa-conceptual.html` to the lab that exhibits it, bundled
with flipping `has_rail: True` for those 2 entries in `nav_map.py` once
their builders get an architecture review.

**Why:** `NETLOGO_MODELS_PLAN.md` §2 already flagged this cross-link gap
before this session started. Separately, this pass's nav rail intentionally
stops at 6/9 dots (see eng review Cross-Model Tension #2) specifically to
avoid announcing stops that don't exist yet — this TODO is what completes it.

**Pros:** Closes the route-dot mismatch cleanly; the "9-stop route" framing
in the source plan becomes real instead of aspirational.

**Cons:** Requires reviewing `build_mapa.py`/`build_tabla.py`'s architecture
first — neither was touched by this session's `/plan-eng-review`.

**Context:** `reviews/UX_ENTRYPOINT_PLAN.md` §3, §6 item 6; eng review at
`~/.gstack/projects/ciegovolador-libertad/m-main-eng-review-20260711-231752.md`.

**Depends on / blocked by:** A fresh architecture review of
`build_mapa.py`/`build_tabla.py`.

## Set up Graphify as a dev tool for this repo

**What:** Index `/home/m/Documents/lab/libertad` with Graphify
(github.com/Graphify-Labs/graphify) so future Claude Code sessions can query
it — same category as `gbrain`, referenced in this project's own skill
tooling preamble.

**Why:** User-requested mid-review (2026-07-11/12), explicitly unrelated to
the UX navigation plan it interrupted. Repo description: "AI coding
assistant skill... turn any folder of code, SQL schemas, R scripts, shell
scripts, docs, papers, images, or videos into a queryable knowledge graph."

**Pros:** Could meaningfully speed up future sessions navigating this
repo's paper/labs/Coq/reviews sprawl — the repo has genuinely dense
cross-references (52 concepts, 69 relations per `NUCLEO.md`).

**Cons:** Unverified setup cost/requirements (auth? indexing time? does it
work offline?) — not yet investigated.

**Context:** github.com/Graphify-Labs/graphify, homepage graphify.com.

**Depends on / blocked by:** None — independent of the UX work.
