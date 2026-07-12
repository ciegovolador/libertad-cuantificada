# TODOs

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
