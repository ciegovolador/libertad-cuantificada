# TODOs

## Conceptual root gaps in the source material (flagged by user, 2026-07-12, session pause)

**What:** While reviewing the ELI5 web platform, the user found gaps that trace back
to `manuscript/paper.md` itself, not just its popularization on the web — i.e. issues
in the source math/framing, not presentation bugs. Specifics not yet captured; user
paused the session before detailing them.

**Why:** Flagged as a blocker-adjacent concern: web-layer ELI5 fixes (this session's
work) can't fully resolve gaps that originate in the paper's own definitions/framing.

**Status:** placeholder — needs a follow-up session where the user walks through the
specific conceptual gaps found, before any paper.md changes are scoped.

**Depends on / blocked by:** User detailing the specific gaps.

## campo-lab: first-5-seconds orientation gap (flagged by user, 2026-07-12)

**What:** `campo-lab.html`'s opening `.eli5` ("¿Alguna vez giraste la cabeza hacia lo
que más te llamó la atención en una fiesta llena de gente? Eso es exactamente lo que
hace este laboratorio") never cashes out what "eso" refers to on screen, and the
canvas gives a first-time visitor two colors of dots — `--persona`, `--region` — with
no legend. The very next paragraph (`.sub`) is dense §2.1–2.2 notation (α_i = ⟨p,e_i⟩,
W_q=W_k=I, softmax) before the reader has been told which dot is "you." User's flag:
"does[n't] say anything, what is the first, what is it referring to" — a first-time
visitor has no clear first action and no idea what the metaphor cashes out to.

**Proposed fix:** (1) rewrite the `.eli5` to close the loop explicitly — name the
dots directly: "la bolita `<rust>` sos vos; las bolitas de colores son las cosas que
compiten por tu atención." (2) Add a one-line "empezá acá" note right above the
canvas, before the technical `.sub` paragraph, e.g. "Arrastrá la bolita rust — mirá
cómo cambian los pesos de cada región." (3) Optionally add tiny on-canvas text labels
("vos" / region names) rendered next to each dot on first load, matching the
`--persona`/`--region` CSS vars already defined.

**Why:** Same first-5-seconds/orientation principle already applied to the other 6
labs (ELI5 callout + clear first action) — campo-lab is the entry point right after
the home page (`RAIL_STOPS[0]`), so this is the highest-traffic page with the gap.

**Status:** proposed, awaiting user confirmation before implementing.

## campo-lab: raw underscore notation reads as unrendered LaTeX (flagged by user, 2026-07-12)

**What:** `build_campo_lab.py`'s `.sub` paragraph (and the "Pesos w_i" h3) use raw
underscore subscripts — `α_i`, `e_i`, `V_i`, `w_i`, `W_q=W_k=I` — instead of real
subscript rendering. Every other lab that shows subscripted math (meta-lab's `v₁,v₂`,
reglas-lab's `θ₀`, `Ĵ₁₁`) uses proper subscript characters/`<sub>` — campo-lab is the
one outlier, and it visually reads exactly like unrendered LaTeX source.

**Proposed fix:** wrap subscripts in `<sub>` tags (`e<sub>i</sub>`, `W<sub>q</sub>`) —
more reliable than unicode subscript glyphs since Unicode has no subscript "q", so
`<sub>` is needed anyway for `W_q`/`W_k`. Apply consistently to both the `.sub`
paragraph and the "Pesos w_i" heading.

**Status:** implementing now (unambiguous fix, matches existing site convention).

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
