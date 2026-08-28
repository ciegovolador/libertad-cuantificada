---
name: deep-review-pass
description: Spawn or run a high-effort structural/style review of the paper — use when the user says some variant of "use opus to review the whole project again, looking for missing links and 2nd/3rd order connections, the goal is to simplify the paper"; "one more ruthless rigorous independent review, use a sliding window and cross-reference everything, contrast with style guide, check linear readability"; "I think we're missing the forest for the trees, what's missing for a linear reading, where's it breaking and why, move development to appendices, keep only conclusions"; or "check paper against coding style, focus on self-references and over-clarification, SOLID DRY KISS YAGNI." A distinct family of requests from `full-project-audit` (which chases new connections) — this one chases *coherence and readability* of what already exists.
---

# Deep review pass

1. **This is usually a request to spawn separate capacity, not to review inline.** "Use
   opus" / "independent review" means the user wants a review that doesn't share this
   session's blind spots and confirmation bias — prefer `/code-review ultra` (or the
   `code-reviewer`/`Plan` agent type) over reviewing it yourself in the same context you
   wrote the content in, when the ask names a model or says "independent."
2. **Structural/macro pass ("forest for the trees")**: is there a genuinely linear
   front-to-back reading path? Check for: content that's development/derivation living in
   the body when only the conclusion is needed there (move derivation to an appendix, keep
   the one-line result in the body — STYLE_GUIDE's own body/appendix convention); loosely
   grouped material that reads as unrelated data dumped together rather than building an
   argument; whether some content belongs in `sources/` instead of the paper at all.
3. **Style pass**: run STYLE_GUIDE.md's own checklist, not a generic one — this project has
   already codified the specific patterns that bit it repeatedly: §I's SOLID/DRY/KISS/YAGNI
   (redundant explanation, unnecessary complexity, unused generality), §VIII "no
   self-reference" (the finished text must never cite its own editing process, an internal
   working file, a superseded section number, or a session date — grep patterns are listed
   there directly), and the "Therefore but not then" distinction (use logical/causal
   connectives — "por lo tanto," "luego" — for implication; reserve temporal "entonces" for
   actual sequence in time; conflating them reads as sloppy even when the math is right).
4. **Cross-reference discipline, the sliding-window part**: check citations and inline
   claims against the *actual current* target, not against what a prior review or your own
   memory says is there — a review's own claims can be wrong (this project's real example:
   a review cited a Coq file as having a "complete formalization" that turned out to be ~30
   lines with one no-op axiom; the fix was a dedicated verification fork that read the file
   before trusting the citation). Verify every "already closed"/"already fixed" claim
   against the live file before building on it, and every renumbering against the current
   state directly, never by composing arithmetic on an older map (STYLE_GUIDE §XVI).
5. **"Simplify by generalising"**: look for 2+ near-identical results, proofs, or
   observations that could collapse into one general statement with instances — this
   project's own established productive pattern (reused Cauchy-Schwarz/AM-GM constructions,
   reused per-axis differentiation techniques, reused discrete-recurrence lemmas across
   unrelated sections). Don't generalize prematurely into an abstraction nothing else needs
   — YAGNI applies to review output too.
6. **Verify a review's own findings before applying them.** Every review-derived edit gets
   checked against the live file first, exactly like `source-integration` step 9 requires —
   a review can itself be built on stale line numbers or a mis-description of what a file
   contains. Expect roughly half of a review's proposed fixes to turn out to be no-ops
   (already correct) once verified — that's normal, not a sign the review was wasted.
7. **Output as a prioritized punch list** (P0 blockers / P1 high-leverage / P2 polish, this
   project's own established format), with each item's real verification status attached —
   not just the review's original claim. Get explicit sign-off before executing any
   structural edit to `manuscript/paper.md` (standing project rule — no edit without asking
   first) or before doing several unrelated fixes as one big sweep; batch by theme.
8. **If a review surfaces a recurring failure mode, feed it back into `STYLE_GUIDE.md` or
   the relevant skill file**, not just into this one paper fix — this project's own
   instruction, verbatim, after catching a repeat offense: "add the issue and prescription
   to the process skill and styleguide to avoid it happening again."
