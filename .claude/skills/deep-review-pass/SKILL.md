---
name: deep-review-pass
description: Spawn or run a high-effort structural/style review of the paper — use when the user says some variant of "use opus to review the whole project again, looking for missing links and 2nd/3rd order connections, the goal is to simplify the paper"; "one more ruthless rigorous independent review, use a sliding window and cross-reference everything, contrast with style guide, check linear readability"; "I think we're missing the forest for the trees, what's missing for a linear reading, where's it breaking and why, move development to appendices, keep only conclusions"; or "check paper against coding style, focus on self-references and over-clarification, SOLID DRY KISS YAGNI." A distinct family of requests from `full-project-audit` (which chases new connections) — this one chases *coherence and readability* of what already exists.
---

# Deep review pass

1. **This is usually a request to spawn separate capacity, not to review inline.** "Use
   opus" / "independent review" means the user wants a review that doesn't share this
   session's blind spots and confirmation bias — prefer a fresh general-purpose agent
   with no project context (`/code-review` reviews diffs, not prose) over reviewing it yourself in the same context you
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
6b. **Sequential, not sampled.** For a review of `paper.md` as a whole, run the relay read
   described in `full-project-audit` step 6a (consecutive chunks, a running notes file handed
   from reader to reader), and state the coverage in the report. Grep finds a phrase; only an
   in-order read finds a restatement that dropped a hypothesis 3,000 lines after its statement.
7. **Output as a prioritized punch list** (high priority: blockers / medium: high-leverage / low:
   polish, in words, no bare codes, this
   project's own established format), with each item's real verification status attached —
   not just the review's original claim. Get explicit sign-off before executing any
   edit to `manuscript/paper.md`, structural or not (CLAUDE.md, «Conventions»: the paper is edited
   only with the user's sign-off in that turn) or before doing several unrelated fixes as one big sweep; batch by theme.
8. **If a review surfaces a recurring failure mode, feed it back into `STYLE_GUIDE.md` or
   the relevant skill file**, not just into this one paper fix — this project's own
   instruction, verbatim, after catching a repeat offense: "add the issue and prescription
   to the process skill and styleguide to avoid it happening again."
9. **A "missing proof pointer" finding is usually a detector artefact — check what KIND of
   pointer the result carries before reporting it.** This project's numbered results point at
   proofs in two different shapes: prose ("*(Demostración: Apéndice G.n.)*") and mechanical
   ("verificado mecánicamente en Coq... ver Apéndice O", formerly §6.4). A grep built for the first reports the
   second as missing. Real example (2026-09-06): an audit flagged Observación 10 as "a
   biconditional with no proof", and it was in fact fully mechanized with 0 `Admitted` — its
   §6.4 row already said so. The genuine gap was one step *inside* it that the paper itself
   declared ∅, which was smaller, real, and closeable. Verify the finding before ranking it,
   or the punch list attacks the wrong thing.
10. **After any restructure, run `analysis/loss_audit.py` — on EVERY changed file, not the
   one you think matters.** The tool exists precisely because this step kept being re-improvised
   as a throwaway script aimed at `manuscript/paper.md`, while the other hundred changed files
   got a pattern-scan for the bugs already anticipated. A detector built from your own
   hypotheses can only confirm them. Run:

   ```
   python3 analysis/loss_audit.py --ref HEAD --map "(old)=new"   # repeatable
   ```

   It chunks the OLD text, normalises both sides to one word stream, and asks whether any
   8-word window of each old chunk survives ANYWHERE in the new file — so reflow and
   reordering are not loss (a line diff once produced 95 false positives against 1 real
   loss), and a *declared* rename is not loss while an undeclared one that destroys a short
   chunk is. Exit code 1 if anything is lost, so it can gate a commit.

   Sort the survivors-less chunks into: reformulated / duplicate removed once / redundant with
   a destination that already says it / **real loss** / **false claim that left with the
   pruning**. Only the fourth needs action; the fifth is a gain. The real loss is typically a
   **dependency** claim ("X before Y because if X falls it breaks Y") hidden among ordering
   rationale — it goes to the dependent site, never back into the index (STYLE_GUIDE §XVIII).

   **Its limit is pinned in `tests/test_loss_audit.py` and matters**: a change *inside* a long
   sentence leaves other windows intact, so this answers "did a claim disappear", never "did
   text change". Anything that must detect change needs a diff. Do not read a clean audit as
   "nothing was altered".

11. **Validate every detector against a hand-read sample BEFORE its output enters a finding.**
   A count is evidence about text, not about defects, and the step between the two is where
   audits go wrong silently. Three findings in one 2026-09-06 pass were artifacts, each with
   a correct number and a false reading: a grep for prose proof-pointers that could not see
   *verification* pointers; a hedge-detector that counted "trivial" in its ordinary
   mathematical sense ("caso trivial", "trayectoria no trivial") as hand-waving; and a
   paragraph splitter that merged consecutive markdown list items and reported 1.000-word
   "walls" where the per-item median was 113. Two of the three had already been built into
   structural recommendations before anyone read the underlying text.

12. **When a fix names something an instance of a conditional theorem, check every hypothesis at
   that point before editing — and treat a census "0 of N" as one sample.** The fourteenth pass
   (2026-10-13) mechanized J = μI at the null rule and wrote "Theorem 1(i) applies" in eight places,
   without checking Theorem 1's own hypothesis, local fast stability, which fails there unless the
   cross value loop opposes (`NullRuleFastStability.v`). The next pass caught it, and its own first
   general-d statement ("only when the spectrum is real negative", from 0 of 15 545 draws) was then
   refuted by a second seed inside the guard test. Before any "X applies / is an instance / only
   when / never": list X's hypotheses and check each (Coq or computation), check the quantifier
   order ("with the regions given, iff" is not "over all configurations, iff"), and rerun a census
   with another seed, preferably from a test so the claim stays checked.

13. **A coherence pass reads in four directions, and every class it finds becomes a guard
   entry.** The 2026-10-15 audit split the paper across four independent readers: (a) each
   Definición against every sentence that invokes it, (b) every symbol against Apéndice A's
   "un símbolo, un significado", (c) each central claim's status and scope on every surface it
   appears on (abstract, §1, §5, §6.1, §7, Apéndice O), (d) NUCLEO and MAPA against the
   paper. Every finding was in the prose, none in the math, and the dominant mechanism was a
   hand-written restatement that dropped a hypothesis. So the output of such a pass is not
   only edits: each verified class gets an entry in `RESTATEMENTS`
   (`tests/test_paper_restated_facts.py`: claim → the scope that must travel with it) or in
   `RETIRED` (`tests/test_paper_notation.py`: a spelling that must not come back) or in
   `OWNED` (same file: a letter that may appear bare only next to one of its declared owners —
   RETIRED stops a reuse that already happened, OWNED the next one), checked
   against the pre-fix text before it is trusted (STYLE_GUIDE §XXII). **Before adding a "dropped" hypothesis, check
   whether the ones the restatement keeps imply it** (2026-11-07, committee round 3): the review said
   Proposición 25's rows dropped «$M$, $W_P$, $W_E$ invertibles», but each row says «los dos lazos
   disipativos», and $\mathrm{sym}(M^\top W_P)\prec0$ already makes those square matrices
   invertible. Proposición 24's «$W_q$ invertible» is not implied (a dissipative $W_qW_v$ only makes
   $W_q$ surjective), so that one got a guard entry. Write the reason a class has no entry in the
   guard's comment, so the next review does not re-add it. When a reviewer's
   number disagrees with the paper, read the artifact before editing: on 2026-10-15 a flagged
   delay census ("escala 1/6") was right and the reviewer's comparison was the wrong one.

14. **Restructuring for readability has two failure modes, and both were measured.** Moving
   detail out of the body is right (STYLE_GUIDE §XXII), but on 2026-10-15 a condensation kept
   the technical words and dropped their definitions, and two claims came out sharper than the
   appendix supports; the re-check found the passages *harder* than before. So after any
   condensation: (a) every dropped number or caveat is in its destination first (move it, then
   cut); (b) every technical term left in the body is defined there or pointed to; (c) the
   first body mention of each appendix result names its appendix (guard in
   `tests/test_paper_readability.py`); (d) run an independent newcomer read of the condensed
   passages before calling it done.

15. **Before collapsing repeated summaries, find what only the summary says.** On 2026-11-06 the
   «collapse the self-descriptions of §5 and §6.1» item had stayed open because §6.1 was the
   only home of a mechanized result, and the body and Apéndice O cited «§6.1, ítem N». So first
   move every claim a summary is the sole home of into its result (or appendix), repoint the
   citations at the result, and only then delete the restatement. Each summary keeps one job
   (STYLE_GUIDE §XVIII); the guard is `test_no_result_lives_only_in_a_summary_section`.

16. **"Read the whole project linearly" means a relay in order, with a ledger of hypotheses.**
    On 2026-11-25 fifteen readers read the paper, the series, the doors and `NUCLEO.md` in order,
    one after another (`reviews/division/lectura-lineal-2026-11-25/`). Each started from a shared
    `libro.md` holding every result with **all** its hypotheses, and appended to it without
    rewriting. Parallel chunk reads had missed what this found, because a reformulation is checked
    against its statement, not against memory:
    - Observación 25's tie was false in general, since the `.v` took the claim's object as a premise;
    - four theorems were cited beyond their object;
    - eight Apéndice O rows were wider than their `.v`.
    Brief: that directory's `README.md`. Applying: `APLICAR.md`. Paper chunks are applied one agent
    at a time; separate files can run in parallel. Lower each ceiling the pass earns. Then read the
    pass's own new text, in order, against the ledger. On 2026-11-26 that read found 9 errors in the
    ~4,150 added words, one inside the rewritten Observación 25.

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
