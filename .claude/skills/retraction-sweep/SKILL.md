---
name: retraction-sweep
description: Apply a scope correction across its ENTIRE surface, not just the document you happened to be editing — use when a review, an audit, or your own verification downgrades a claim ("this is not (H1) closed, it's one of three clauses"; "the biconditional is false at b=c=0"; "that composition is asserted in prose but no file performs it"), or when the user says "look for similar issues and contradictions in the whole project", "fix it from the root cause", "did the fix land everywhere". Distinct from `deep-review-pass` (which FINDS problems) and `triage-landed-review` (which ranks them) — this one is about a correction you have already decided to make actually reaching every copy.
---

# Retraction sweep

**The failure this exists to prevent** (2026-09-10, measured): two independent reviewers
swept the project and found sixteen incoherences. **Six of the eight most important were a
single mechanism** — a scope correction had been applied to `manuscript/paper.md` and to the
`.v` header, while `sources/coq-verification-table.md` and the `sources/*.md` note that
originated the result kept the older, stronger claim. Not one of the six was a mathematical
error. All six were bookkeeping.

It is worse than leaving stale prose in one place: a reader who wants to **check** a ⊢/◐/∅
mark goes to the detailed table, which is exactly where the overclaim survived. The
retraction landed in the document the skeptic doesn't consult.

1. **Enumerate the surface BEFORE editing, and write the list down.** A claim in this project
   typically lives in five places: `manuscript/paper.md` (body prose **and** the Apéndice O row —
   these are two separate edits and the front matter is a third), `sources/coq-verification-table.md`,
   the `sources/*.md` note that introduced the result, the `.v` file header, and `NUCLEO.md`
   if it names the result. Editing the one you had open is the default failure, and it feels
   complete because the document you were reading is now correct.

2. **`grep` the original sentence, not the topic.** The overclaim survives verbatim far more
   often than paraphrased — `grep -rn "sólo pidiendo más temperatura"` found the surviving
   copy instantly when a topic search for "temperatura" returned ninety hits and hid it. Grep
   the exact string you are about to delete, across the whole repo, and fix every hit before
   you write the replacement anywhere.

2b. **Then grep the claim by meaning, because a paraphrase survives a verbatim grep.** 2026-10-30:
   Apéndice F's «la conexión residual es la versión suave» was corrected to «two wirings of one read
   b(T)», and the verbatim grep came back clean. But §2.3 made the same claim in other words:
   «las dos libertades del cuerpo se apliquen al autómata sin traducción intermedia». An editorial
   review found it the same day. For a correction about how two things relate, grep for the two
   endpoints appearing together (here «autómata» near «libertad» or «residual»), read every hit,
   and add the paraphrase to the guard's patterns.
3. **The headline is a separate claim from the body — check it separately.** Three of the six
   cases had a body that already told the truth under a bold heading still announcing the
   strong version: *"El umbral de temperatura compone hacia small-gain"* heading a paragraph
   explaining why it does not; *"(i)-(v) TODOS mecanizados, incluido (iv) — cerrado en su
   totalidad"* heading a cell that lists further down what (iv) still needs. The headline is
   the only part that gets read when scanning, so a corrected body under an uncorrected
   headline is a net negative — it looks verified.

4. **Check the direction of every disagreement you find, and don't assume the paper is
   right.** The two tables disagreeing is a finding either way, but the fix differs: if the
   paper is the conservative one, lower the table's glyph; if the table knows something the
   paper doesn't, raise the paper's and say why. And a guard can outrank both — a reviewer's
   "the line count is 32158, the paper says 32162" was **wrong**, caught by the project's own
   `test_paper_coq_counts_match_the_tree`, because `cat *.v | wc -l` loses files with no
   trailing newline. Run the guard before applying a numeric correction.

5. **Expect roughly a quarter of a reviewer's findings to be detector artifacts, including
   your own.** Verify each one against the live file before editing — this project's rate has
   held at about that across several audits (2026-09-06: three of an audit's findings were
   right-count/wrong-interpretation; 2026-09-10: "§6.4 marks the slow half of a.s. boundedness as ∅" was wrong
   because §6.4 has no row for it at all). A finding that dissolves on inspection is normal and
   costs one `sed -n`; an unverified finding applied as an edit costs a false retraction.

6. **Then close the class mechanically, not just the instances.** Six instances of one
   mechanism is a missing guard, and the guard is usually cheap and asymmetric. The one added
   here — `tests/test_coq_table_drift.py::test_detailed_table_never_claims_more_than_the_paper`
   — parses the glyphs of both tables and fails only when the detailed table claims **more**
   than the paper's Apéndice O, formerly §6.4 (the table being more conservative is legitimate: it is per-file and may cover
   part of a result). **Verify it non-vacuous by injecting the defect** before trusting it,
   per this project's standing practice. It found, on its first run, a case neither
   independent reviewer had reported.

7. **Watch the subject-extraction trap when writing such a guard.** The first version fired
   nine times and seven were noise: it matched any result label a row's prose *mentioned*
   (the fast-stability coupled-map row cites "Definición 7" without being about it), and it collapsed
   part specifications, comparing §6.4's ∅ for "Proposición 3(ii)" against the table's ⊢ for
   "Proposición 3(i,iii–iv)" — different clauses of one statement. Take the label only from
   the **leading run** of the first column, and keep the part spec so different parts never
   compare. A guard that cries wolf gets muted, which is worse than not having it.

7a. **A guard conditioned on a phrase disappears when the phrase is reworded, and so do inline
   copies of a mark.** 2026-10-30: `test_cocoercivity_claim_has_its_composition` asserted only
   `if "ya no se importa" in paper`; a correct rewording removed the phrase and the test passed
   while checking nothing. Locate the object the claim is about (the Apéndice O row) and fail
   loudly if it is missing. The same audit found body parentheticals «(Proposición 5, Apéndice
   B.4, ◐)» left behind after their rows went ⊢. `test_inline_body_marks_match_apendice_o` now
   compares every inline mark with Apéndice O. And a living document's link must be followable:
   `ref:<uuid>` opens nothing in a Markdown viewer, so `analysis/doc_refs.py` now writes
   `paper.md#<heading> "ref:<uuid>"` and `test_generated_links_open_the_paper_at_a_real_heading`
   checks every anchor.
   **A substring test on a `.v` file is not a composition check.** The same day, the rewritten
   guard still asserted `"o19_margin_derived" in source`. The name also sits in the header
   comment and in the lemma's own definition, so a second independent check injected a proof
   that assumed the margin and the fixed point, and the guard passed. Strip comments, follow
   the proof of the main theorem through the lemmas of the same file (`_reaches` in
   `tests/test_floor_and_reading_claims.py`), check the statement's shape (the fixed point is
   produced, the margin is the derived function), and pin the Section premises so a new one
   fails until someone checks it against the paper.

7b. **A notation rename is a retraction too, and it must compile.** On 2026-11-06 the day's
   renames reached the paper only: the supplementary table, `coq/TEST_SUMMARY.md` and NUCLEO kept
   $\rho+\kappa$, $w_t$ and $\rho_k$. Five formulas also came out as `\lec_G` and `\etac_{qv}`,
   because the replacement glued the new letter to the preceding command. Leave a space after every
   replaced command. Run `test_every_latex_command_in_the_paper_exists`, and add the old spelling
   to `RETIRED_DOCS` (which scans both tables) as well as to `RETIRED`.
8. **Finish with the authoritative run** — `LIBERTAD_REQUIRE_COQ=1 LIBERTAD_REQUIRE_LIFEGPT=1 .venv/bin/pytest tests/`, the one command in CONTRIBUTING.md «Cómo correr
   la suite»; without the LifeGPT variable 13 tests skip silently — and never
   pipe it (`| tail` returns tail's exit code; three failures once reported success). Report
   the sweep as: findings verified / findings dissolved / edits applied / guard added and its
   non-vacuity evidence. Nothing gets committed unless the user says so that turn.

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
