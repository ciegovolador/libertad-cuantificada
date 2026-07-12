# TODOs

## Referee report follow-ups (Fable review, 2026-07-12, should-fix items not yet applied)

Must-fix items already fixed (commit `b149998`): fabricated Apéndice I quote in §4.5,
J.8 citation author-order + phantom duplicate, J.9's I.1/I.4 scope error. Remaining
should-fix/nitpicks from the same referee report, not yet applied:

- J.9's "$d_{Lev}(C,C')$ ... verificar si su límite a $T\to0^+$ coincide con la cota de
  la Proposición 14" compares a distance to a bound — ill-posed as phrased ("es
  compatible con / está dominada por" instead of "coincide con").
- J.9 cites Apéndice I.3 for the glider/block cell counts; I.3 mentions gliders and
  still-lifes but never states cell counts explicitly — verify or cite Apéndice I.3's
  actual text / Gardner 1970 directly instead.
- J.8: "$C$ ... literalmente la forma del tablero" — in Apéndice I the board is $E$;
  $C$ is each *player's own* shape. Only the environment-player's $C$ happens to equal
  the board shape. Tighten the phrasing.
- J.9's "Falta (ii)" (formalizing $\hat C$ as separate from $C$ in Definición 1) should
  say explicitly this requires first promoting $C$ to a formal object in Definición 1,
  which the paper currently never does (Definición 1 only defines $C_i:=W_k e_i$, a
  family, not a single $C$).
- Bibliography ordering nitpick: entry 32 (Hidalgo y Hausmann 2009) and entry 33
  (Hidalgo, Klinger, Barabási y Hausmann 2007) are same-first-author — should be
  chronological (2007 before 2009), currently reversed.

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

## SESSION HANDOFF — read this first (2026-07-12, ran out of tokens mid-session)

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

## Add ELI5 onboarding to mapa-conceptual.html and tabla-periodica.html

**What:** Same treatment as the 6 interactive labs (`/qa`, 2026-07-11,
commit `badff43`) — a one-sentence, jargon-free callout before the existing
technical intro paragraph.

**Why:** `/qa`'s pedagogy audit found both pages open with dense intros
("52 objetos del proyecto y 69 relaciones... en el mismo vocabulario
epistémico que usa el paper: ⊢ demostrado, ~ conjetura...") with no
plain-language on-ramp, same pattern found and fixed across the 6 labs.

**Pros:** Consistency — a reader who got the ELI5 treatment on the labs
and then clicks through to the concept map or periodic table hits the same
citation-soup problem the labs just fixed.

**Cons:** Lower priority than the labs were — these are reference/index
tools a reader typically reaches *after* the labs build intuition, not a
primary entry point. Not urgent.

**Context:** See `.gstack/qa-reports/qa-report-libertad-pedagogy-2026-07-11.md`
for the full audit and the pattern used (`.eli5` CSS class, warm
accent-soft callout box, `var(--font-display)` italic).

**Depends on / blocked by:** None — same pattern, straightforward to apply.

## Paper→lab chips + toolbar target="_blank" fix

**What:** "▶ probalo en el lab" chips post-heading in the paper (§2, §3,
§4.1, §4.5, Ap. H, Ap. I), generated from `analysis/nav_map.py`'s route
data — not hand-written into `paper.md`. Also remove `target="_blank"` from
the paper's own toolbar (`build_web.py:424-433`) so navigating to a lab
doesn't spawn a new tab and disable the back button, except for the PDF link.

**Why:** `/plan-eng-review` (2026-07-11/12, UX entry-point pass) found via
`grep -n "lab.html" manuscript/paper.md` that the paper has zero outbound
links to any lab — a reader hitting "Reina Roja" in §3 has no path to
`meta-lab.html` except the generic toolbar.

**Pros:** Closes the one-directional gap (labs already link back to their
paper section as of this pass); makes the paper→lab→paper loop actually work.

**Cons:** Touches `build_web.py`, which wasn't architecture-reviewed this
session — deferred specifically to keep this pass's diff small (Step 0 scope
reduction, 14→9 files).

**Context:** `reviews/UX_ENTRYPOINT_PLAN.md` §3, §5; eng review at
`~/.gstack/projects/ciegovolador-libertad/m-main-eng-review-20260711-231752.md`.

**Depends on / blocked by:** `analysis/nav_map.py` existing (lands with this
pass, T1).

## Mapa/tabla cross-links to labs + extend nav rail to 8/9 dots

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
