---
name: source-integration
description: Vet a new file in sources/ for integration into manuscript/paper.md. Use when the user adds a new source and asks whether/how it connects to the paper, or asks to "check the new sources follow the process."
---

# Source integration

Order matters — earlier steps gate later ones; don't skip ahead.

1. **Missing connections, 2nd/3rd-order effects.** Read the new source in full. List what
   it claims connects to the project, then look past that list: check `NUCLEO.md` and
   sibling files in `sources/` for related objects it doesn't mention. A connection is
   2nd-order if it's a direct implication of something the source states; 3rd-order if it
   only shows up once you combine the source with a second, separate source or with the
   paper's own open-problems list (§5 in this project).
2. **Place each connection.** For every candidate, name the exact paper section/definition
   it would touch (grep for it, don't guess) and the exact sibling source it overlaps or
   conflicts with. A connection with no concrete landing site is not ready yet.
3. **Creative pass.** Before rigor, generate candidates freely — analogies, structural
   parallels, "this looks like X from §Y." Write them down even if some won't survive
   step 4. This step exists so step 4 has real material to filter, not to produce the
   final list itself.
4. **Rigorous match — the filter.** For each surviving candidate, check it against the
   paper's actual definitions (read the definition, don't recall it): matching
   variable category (endogenous vs. exogenous, measured vs. designed), matching
   direction of implication, no silent scope change. Reject or narrow anything that
   fails — an analogy that conflates categories (e.g. mapping an environment-determined
   quantity to a model-emitted one) is a bug, not a stretch, and should be corrected in
   the source file, not carried forward.
5. **Verify with Coq if the source ships a `.v` file.** Run
   `./coq/check.sh theories/<File>.v` — do not trust a source's own "proved"/"Qed" table
   without running it. A `Qed` in the file's prose is a claim, not a result, until the
   checker confirms it. If it fails, fix the proof (common jsCoq failure modes: a tactic
   chain where the first tactic already closes the goal and the next has nothing to act
   on — wrap the second in `try`; `field`/`ring` choking on a symbolic `_ ^ (S n)` — force
   reduction with `simpl pow` first; `rewrite` issued before the `unfold` that exposes its
   target — reorder them). Update the source's own status table to match what actually
   compiled, including honest admit counts.
6. **Paper integration — last, and only what step 4 cleared.** Classify each surviving
   connection as **add** (new forward-pointer sentence, no existing text touched),
   **replace** (existing paper text is now wrong or superseded), or **integrate**
   (extends an existing section's table/list). Before writing anything into
   `manuscript/paper.md`, check `sources/` for a same-session or same-day reconciliation
   note that already settled framing on the section you're about to touch — a fresh
   connection does not override a recorded decision. Default to proposing the edit and
   asking, rather than applying it, unless the user has already said to proceed.
   If a connection exposes a real gap (an unclosed hypothesis, a missing proof, an
   (H1)-style condition), default to proposing a fix for the root cause, not a caveat
   that states the gap more clearly — a scope disclaimer is the fallback when the real
   fix is out of scope for this pass, not the first move.
7. **Document.** Append a numbered section to the source file itself (not a separate file)
   recording: what was checked, what was found, what was corrected, what Coq verification
   showed, and the final add/replace/integrate recommendation with exact paper location.
   This is the audit trail — a future session should be able to read it and know what's
   already been vetted vs. still speculative.
