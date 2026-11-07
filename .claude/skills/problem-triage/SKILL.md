---
name: problem-triage
description: Three-way triage for a newly-found gap, inconsistency, or apparent falsification — use when the user asks some variant of "does this mean the paper is false? what can be saved? can we work backward from what's already known to find alternatives to the missing part?" or "let's brainstorm about this — can we solve it? can we demote it? can we change the theory?" Distinct from `full-project-audit` (which chases new connections from a result that landed cleanly) and `attack-coq-gap` (which assumes the target and fix are already chosen) — this skill is for the moment right after something looks broken and the fix isn't obvious yet.
---

# Problem triage

A finding that looks like a falsification or a hole is not automatically a crisis, and it
is not automatically fixable either — the job here is to sort it into the right one of
three buckets before doing anything else, not to default to either "panic and retract" or
"assume it's fine and push through."

1. **(a) Fix the root cause.** Can the actual gap be closed — a missing proof written, a
   stronger hypothesis found that still holds in the cases that matter, a corrected
   derivation that recovers the claim? This is the default to reach for first (matches this
   project's standing root-cause rule: a scope caveat is the fallback when the real fix is
   out of scope, not the first move) — but only when there's a genuine finite path to it,
   not a hope that one exists.
2. **(b) Demote or retract, honestly.** If (a) isn't reachable, is the claim actually false
   as stated, or true only in a narrower scope than claimed? Say so plainly and correct the
   text — a scope-narrowed, honestly-labeled result (`◐` instead of `⊢`, a restricted
   hypothesis made explicit, a counterexample recorded alongside the positive case) is a
   completed, valuable result, not a failure. This project's own history has multiple clean
   examples of exactly this (a claimed identification between two objects that turned out to
   be dimension-only coincidence, a motivation that turned out to be a category error) —
   retracting cleanly and recording why is real work, treat it as such in the report, not as
   an apology.
3. **(c) Change the underlying approach.** If neither (a) nor (b) resolves it cleanly — the
   claim is genuinely important and genuinely not recoverable as stated — is there a
   different technique, a different object, or a different framing that gets the same
   payoff a different way? This is the least common outcome and the most expensive to
   pursue; don't reach for it before ruling out (a) and (b) with an actual attempt, not a
   guess that they won't work.
4. **Work backward from what's already solid.** When the gap threatens something the
   project has already invested in, explicitly ask what's already known/proven that's
   adjacent to the missing piece, and whether it can be repurposed — this project's own
   phrasing for this move: "work backward from the things already known to find
   alternatives to the missing part." Check `sources/coq-verification-table.md` and
   `NUCLEO.md` for neighboring closed results before assuming nothing nearby helps.
5. **Report the verdict as one of the three buckets explicitly**, not as a vague "this needs
   more thought." If the honest answer is (b), don't soften it into "this could use
   strengthening" — say what's false or too narrow, and what the corrected claim actually is.
6. **Whatever the outcome, persist the reasoning**, not just the conclusion: a `sources/*.md`
   note or a `NUCLEO.md` line explaining WHY (a) failed and (b) was chosen (or vice versa) —
   a future session hitting the same-looking gap needs the reasoning, not just today's
   verdict, to avoid re-litigating it from scratch.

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
