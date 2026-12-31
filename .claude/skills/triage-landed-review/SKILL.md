---
name: triage-landed-review
description: Respond to a review document that already exists (someone else produced it, or a prior session did) — use when the user says some variant of "check the new review and address it," "look for a new one," "focus just on the new review, create an action plan," or "there's a new review, address the points not related to X." Distinct from `deep-review-pass`, which is about REQUESTING/RUNNING a fresh review — this skill starts from a review that has already landed in `review/`, `reviews/`, or `sources/` and needs a response.
---

# Triage a landed review

1. **Find it before trusting it exists.** "Look for a new one" is a literal instruction —
   check `review/`, `reviews/`, and recently-modified `sources/*.md` for anything not yet
   read this session. Don't assume the most recently-discussed review is the only one; more
   than one can land in the same window.
2. **Verify every claim in the review against the live repo before acting on any of them —
   do not trust a review's citations, file descriptions, or "already done" claims at face
   value.** This project's own concrete example: a review confidently described a Coq file
   as having a "complete formalization, jsCoq-verified" with a ten-row theorem table; the
   actual file was ~30 lines with one no-op axiom. A dedicated verification pass (read the
   file, don't cite the review's description of it) caught this before it propagated into
   an action plan. Budget real time for this — expect roughly half of a review's proposed
   fixes to turn out to be no-ops (already fixed) or corrections-to-the-review once checked,
   not because reviews are unreliable in general but because this project's own state moves
   fast enough that a review is stale by the time it's acted on.
3. **Convert survivors into a prioritized action plan**, this project's established
   high priority (coherence blockers) / medium (high leverage) / low (polish) shape, written out
   in words (persisted docs carry no bare codes like P0 or D1), plus explicit numbered **decision
   points** for anything that needs the user's judgment rather than
   just execution (scope calls, "is this worth the Coq effort," structural rewrites).
   Write the plan as its own document in `reviews/<topic>/` (indexed in that folder's README;
   editorial reports go to `reviews/division/`), not a chat-only plan — the older convention was a
   named "acción sobre `reviews/<name>.md`" file in `sources/` — so the corrections
   found in step 2 are preserved as a permanent record, not lost to context.
4. **Respect scope filters exactly** when given ("address points not related to X") — a
   partial-scope ask is a real constraint, not a suggestion to triage everything and
   silently include the excluded part anyway.
5. **High-priority items execute after explicit approval**, one coherent pass; decision points (structural,
   `manuscript/paper.md`-touching) decisions wait for the user even when the fix seems
   obvious — never let "the review said so" substitute for the standing "ask before editing
   paper.md" rule.
6. **When a fix is applied, update the review-response doc itself** with what was executed,
   what was rejected and why (a review claim that turned out to be wrong or already-stale
   is worth recording explicitly, not silently dropped), and what's deferred pending a
   decision — matching `deep-review-pass`'s own step 6 in spirit, applied here to a review
   someone else produced rather than one you just ran.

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
