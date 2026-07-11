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
