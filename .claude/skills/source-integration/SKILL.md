---
name: source-integration
description: Vet a new file in sources/ for integration into manuscript/paper.md. Use when the user adds a new source and asks whether/how it connects to the paper, or asks to "check the new sources follow the process." Also use when a derivation originates directly in conversation (no sources/ file yet) and might touch manuscript/paper.md — step 0 creates the file first.
---

# Source integration

Order matters — earlier steps gate later ones; don't skip ahead.

0. **No derivation reaches `manuscript/paper.md` without a `sources/` file first — write it
   before or alongside the edit, never after.** This applies whenever the math originates
   directly in conversation (an exploration, a "what if," a user-posed question worked out
   live) rather than starting from an already-written source file — the common case this
   step exists for. Write the file using the standard header (`src:`, `title:`, `o/:`,
   matching any recent `sources/*.md` for the exact fields) and the sections steps 1-7
   below produce anyway (what was checked, what was found, what's derived vs. proposed,
   what Coq/DOI verification was or wasn't done, the integration recommendation) — this is
   not extra work, it's writing down what steps 1-7 already require, before instead of
   after. If the result turns out not to survive step 4's rigor filter, the file still
   gets written — recording a well-checked null result (see step 4's own note on this) —
   it just never reaches `paper.md`. **Found this way:** a derivation (κ₀ as a fourth scale
   of Apéndice B's stability frontier, `sources/cuarta-escala-frontera-critica-kappa0.md`)
   was worked out directly in chat, verified numerically, and written straight into
   `manuscript/paper.md` and `NUCLEO.md` in the same turn — no `sources/` file existed
   until a later pass wrote one retroactively to close the gap. The math held up on
   recheck, but the audit trail (what was tried, what was rejected, what's still open)
   existed only in the conversation transcript until then, one context-compaction away
   from being lost entirely. A `NUCLEO.md` bullet is not a substitute: it records the
   conclusion, not the reasoning a future session would need to extend or challenge it.
1. **Missing connections, 2nd/3rd-order effects.** Read the new source in full. List what
   it claims connects to the project, then look past that list: check `NUCLEO.md` and
   sibling files in `sources/` for related objects it doesn't mention. A connection is
   2nd-order if it's a direct implication of something the source states; 3rd-order if it
   only shows up once you combine the source with a second, separate source or with the
   paper's own open-problems list (§5 in this project).
   **Check for asymmetric coverage — the negative half present, the positive half missing.**
   For each claim the source supports, check whether `paper.md` already states the caution/
   limit/caveat side of it without ever stating the constructive claim the caution is a
   caution *about*. This is a specific, recurring failure mode, not a generic gap: a first
   integration pass can correctly verify "nothing new" — the constructive claim may already
   be derivable from existing paper content, or written elsewhere in `sources/`/`NUCLEO.md`
   — and still miss that only the defensive half made it into the paper's own prose. Grep
   for the limiting statement (the caution is usually more findable — it reads as a warning)
   and check the paragraph immediately around it: if the thing being limited was never
   itself asserted in the paper's own voice, that's a real, addressable gap even when
   "no new math" is the correct verdict. Default to drafting the constructive half before
   concluding a source adds nothing — a source that only sharpens an existing caveat without
   ever getting credited for the claim underneath it is a sign the first pass optimized for
   avoiding an overclaim rather than for making the paper as clear as the source material
   allows. (Found this way: `paper.md:1154-1157` had the Wittgenstein/Bender-Koller caution
   on reading attention weights as meaning, but no paragraph ever stated the constructive
   claim it's cautioning — that embeddings/word2vec are the mechanism that makes $S$
   measurable at all, already present in `NUCLEO.md §0` — until a second pass added it.)
2. **Place each connection.** For every candidate, name the exact paper section/definition
   it would touch (grep for it, don't guess) and the exact sibling source it overlaps or
   conflicts with. A connection with no concrete landing site is not ready yet.
3. **Creative pass.** Before rigor, generate candidates freely — analogies, structural
   parallels, "this looks like X from §Y." Write them down even if some won't survive
   step 4. This step exists so step 4 has real material to filter, not to produce the
   final list itself.
   **Always generate both a continuous and a discrete route, not just the first one that
   comes to mind, when the question is "how does X change" / "what is X's dynamics."**
   Don't stop at the first working formulation and call the creative pass done — the two
   routes are frequently unequal in strength, and which one is "native" to this paper's
   actual framework isn't obvious until both are tried. The goal is to make the connection
   work, in whichever form is strongest — switch mathematical technique mid-pass if the
   first one is merely adequate and a different one is exact. Concretely: derivatives,
   fluctuation-response, ODEs, and variance identities are the continuous route; edit
   distance/graph paths, transition systems, and vertex-to-vertex jumps under $T\to0$
   softmax-to-argmax collapse (Proposición 1, "el AC clásico es atención a temperatura cero" — not Proposición 5, which is the perturbation-measurement principle; grep the statement before citing a number) are the discrete route — this paper has
   machinery for both, and a candidate that looks weak or approximate in one can be exact
   in the other. (Found this way: the first pass on "how does subjectivity $S$ change"
   centered on the continuous fluctuation-dissipation identity `∂b/∂N=(1/T)Cov_w(V,C)` and
   treated it as the answer. A second pass, prompted to also try the $T\to0$ discrete
   limit, found that $b$ there collapses onto a *vertex* of the value repertoire, not a
   point in its hull — turning "how S changes" into an exact discrete transition system
   where the jump size $\|\Delta b_t\|$ equals the Addendum-a-H.6 edge metric exactly, no
   approximation and no extra tied-weights condition, strictly stronger than the continuous
   version it was first mistaken for the whole answer. Neither route was wrong; the
   discrete one was simply better and would have been missed by stopping at the first
   working formulation. See `sources/red-de-s-dinamica-subjetividad.md` §2b/§3.)
4. **Rigorous match — the filter.** For each surviving candidate, check it against the
   paper's actual definitions (read the definition, don't recall it): matching
   variable category (endogenous vs. exogenous, measured vs. designed), matching
   direction of implication, no silent scope change. Reject or narrow anything that
   fails — an analogy that conflates categories (e.g. mapping an environment-determined
   quantity to a model-emitted one) is a bug, not a stretch, and should be corrected in
   the source file, not carried forward.
   **Also check for hidden consolidation, not just correctness (STYLE_GUIDE §XV):** if
   the candidate invokes the same externally-imported theorem (same author+year) as an
   existing result, for the same structural hypothesis, it may be a corollary of that
   result rather than a parallel one — `grep -n "<Author, Year>" manuscript/paper.md`
   across the whole file is the cheap first check. Don't merge on citation-sharing
   alone — verify the shared hypothesis is real (same technique, not just same source
   cited for different reasons) before proposing a merge.
5. **Verify with Coq if the source ships a `.v` file.** Run
   `./coq/check.sh theories/<File>.v` and native `coqc` (`tests/test_coq_native_build.py`): the
   two toolchains disagree on self-containment and on old jsCoq stdlib names — do not trust a source's own "proved"/"Qed" table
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
   unclosed-scope condition), default to proposing a fix for the root cause, not a caveat
   that states the gap more clearly — a scope disclaimer is the fallback when the real
   fix is out of scope for this pass, not the first move.
   **Check for forward dependency before choosing where new content lives.** If the new
   statement is going into an appendix, ask whether body text (§1-§7) will need to cite
   it before the reader's linear path reaches that appendix. If yes, don't just place it
   at the appendix and point back with a bare "Proposición N" citation — give the body a
   self-contained one-line statement of the fact it actually needs, with the appendix
   holding the full proof (STYLE_GUIDE §XIII; found this way: the body cites "Proposición
   12(i)" at §4.5.8 to claim A is non-identifiable, but Proposición 12 itself isn't
   stated until Apéndice L, 1900 lines later — a front-to-back reader hits the citation
   with nothing to resolve it against). Also check whether the new content needs its own
   numbered slot at all, or whether a `bis`/`ter` suffix on an existing nearby result
   would create less numbering debt than a full new entry appended wherever convenient —
   a single well-placed suffix is fine; a growing family of them (`1bis`, `1ter`, `3bis`,
   `G.3bis`, ...) is the paper telling you the numbering scheme itself needs attention,
   not that another suffix is the answer.
7. **Document.** Append a numbered section to the source file itself (not a separate file)
   recording: what was checked, what was found, what was corrected, what Coq verification
   showed, and the final add/replace/integrate recommendation with exact paper location.
   This is the audit trail — a future session should be able to read it and know what's
   already been vetted vs. still speculative.
8. **If this pass renumbers anything (a reference list, a Proposición/Observación),
   recompute the full mapping from the modified file directly — never by composing
   arithmetic on top of a previously-computed mapping (STYLE_GUIDE §XVI).** Every
   additional insertion invalidates any old→new map computed before it; a second
   "small" shift applied on top of the first is where silent off-by-N errors live.
   After renumbering, grep the whole repo (not just `manuscript/paper.md`) for the old
   citation pattern (`referencia N`, a Proposición/Observación name) — `sources/*.md`
   files that recorded "this is now referencia N" go stale silently otherwise. Also
   grep every newly-added inline citation to confirm it has a matching reference-list
   entry — a citation mentioned in prose with no list entry is the cheapest mistake to
   make while drafting and the most expensive to catch late.
9. **Don't trust a review pass as "clean" — verify (STYLE_GUIDE §XIV).** Passing an
   audit exhausts that audit's scope; it doesn't graduate the document. A location that
   was JUST fixed is more suspect than one untouched, not less — that's where a manual
   translation, a `sed`, or a rushed judgment call had the most recent chance to
   introduce something new. Mechanical fixes with an automated before/after check
   (`grep -c`, `./coq/check.sh`) held up reliably in this project's own history; the one
   fix that broke something was a manual number-translation done from memory under time
   pressure, with no independent check. When a fix can't be made mechanical, verify it
   against something outside your own head (a sibling citation of the same object, the
   authoritative table, a fresh re-read of the target) before trusting it. For any
   large-scope change (a renumbering, a table merge, anything touching dozens of sites),
   budget more than one independent verification round before calling it done — this
   project's own repeated experience is that each additional independent pass over the
   same text finds real things the previous pass missed, not noise. This applies to
   review findings themselves too: verify a review's claim against the live file before
   applying its suggested fix — a review can be built on numbering or line references
   that already drifted by the time you read it.

## Cadence: no wall of text (STYLE_GUIDE §XXIII)

Whatever this skill writes, whether paper prose, a source note, a review or a report, keeps the
first draft's cadence:
- one claim per sentence, about twenty words;
- each paragraph opens with its claim and stays under 120 words;
- at most four prose paragraphs before a break (a heading, a list, a displayed formula, a table
  or a statement);
- each section closes on what changed for the reader, not on its last caveat.

When the text under review breaks these, report it as a finding with the numbers from `cadence()`
in `tests/test_paper_readability.py`. Never fix it by chopping an argument into bullets: a break
has to be earned. The paper's body has a ceiling that only goes down
(`test_paper_body_cadence_does_not_get_worse`). A rewrite that lowers a number lowers the ceiling
in the same change.
