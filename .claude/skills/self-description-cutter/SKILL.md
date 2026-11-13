---
name: self-description-cutter
description: Cut text whose subject is the text itself — use when the user says some variant of "cut the self-description", "the paper talks about itself", "too many summaries", "merge the abstract, intro, contributions and scope", "terminate the meta text", "remove what describes the paper instead of saying the thing", or when `tests/test_essence.py::test_self_description_only_shrinks` fails or its ceiling should come down. Measures it, finds each passage, moves any claim that lives only there into its result, cuts the rest, and lowers the ceiling. Never deletes a claim, a hypothesis or a scope that has no other home.
---

# Self-description cutter

**The enemy.** Self-description is text whose subject is the text: what the paper shows, where something
lives, what is new, what is proved, in what order to read. It grew without pause: about 5 % of the body
in the first draft, 22 % on 2026-07-09, 33 % on 2026-11-07. No review ever cut it, and four sections said
the same results in different words (the abstract, §1, §1.1 and §6.1). Every copy is a restatement that
can drift and drop a hypothesis (`coherence-audit-restatements-drop-hypotheses`). It also pushes the
roots out of the door (estrategia editorial §10).

**What is not the enemy:**
- the door: the abstract and §1 must say the thesis once, with its roots;
- a scope sentence attached to its claim («con $W_q$ invertible»), which is the claim;
- related work, which is about other people's work;
- a volume's «Lo que cambia para el lector», which is about the reader, not the text;
- Apéndice O, the ledger, whose job is to list. It is counted apart, as a table, never as prose.

## 1. Measure

```
python3 analysis/essence_check.py   # «autodescripcion», % of the body
```

The sections counted are in `SECTION_CLASS`. On 2026-11-07 they were §1.1, §5, §6.1, §6.3 and §6.4. After the first cut the same day they are §5.1 and §6.1: §1.1 and §6.3 were cut, §6.4 moved to Apéndice O.1, and §5's scope and refutation tables were reclassified as content («alcance»).

Inside the other sections, find self-describing sentences with these patterns, and read every hit,
because a pattern is not a finding (`three-findings-were-detector-artifacts`):
- «este trabajo», «este paper», «el texto», «el cuerpo», «se presenta», «se muestra que»;
- «como se vio», «más abajo», «más arriba», «a continuación»;
- «qué es nuevo», «contribuci», «el resto del», «se organiza», «mapa de lectura»;
- a sentence whose only content is a pointer («ver Apéndice K», «§4.5 lo detalla»).

## 2. Classify each passage before touching it

| Kind | What to do |
|---|---|
| **the only home of a claim** (a number, a hypothesis, a comparison stated nowhere else) | move the claim into its result or section first; only then cut (`summary-is-never-a-results-only-home`) |
| **a duplicate** of a statement that lives in its result | cut |
| **navigation the reader needs** («the proofs are in Apéndice G») | one line, once, at the door or in the appendix that holds them, never in each section |
| **a status recap** (⊢, ◐, ∅ restated in prose) | cut: the mark lives in the statement and in Apéndice O |
| **a scope that travels with a claim** (`RESTATEMENTS`) | keep it, attached to the claim, in the same sentence |
| **a self-assessment** («los resultados formales son elementales», «lo nuevo es el marco») | STYLE_GUIDE §IX-bis: keep what names what is not proved, delete what rates what is |

## 3. Cut, then prove nothing was lost

1. Back up the file to the scratchpad.
2. Cut one class of passage at a time, not one section at a time.
3. Run the loss audit by sentence against the backup, on every changed file:
   `python3 analysis/loss_audit.py --ref HEAD <files>`. Sort each lost chunk into reformulated, duplicate,
   redundant with a destination, real loss, or false claim. Only a real loss goes back in, and it goes to
   its result, not to a summary.
4. Run `tests/test_paper_restated_facts.py`, `tests/test_paper_readability.py` and `tests/test_essence.py`.
   Also run `tests/test_acronyms_spelled_out.py`. A cut can remove the place where something is
   first introduced, and then the next use becomes the first one. On 2026-11-12, condensing §6.2
   removed the only spelled-out «WASM (WebAssembly…)», and cutting a list of locations in §4.5 removed
   Definición 9's first pointer to its appendix. Re-introduce it at the new first use, not back in the cut
   passage. Also: a cut shrinks the body, so a ratio ceiling (self-description share, pointers per
   thousand) can fail with nothing added. Answer that by cutting, never by raising the ceiling.
5. **Lower `SELF_DESCRIPTION_CEILING` in `tests/test_essence.py` to the new value, in the same change.**
   A cut that does not lower the ceiling can come back.

## 3b. What the first cut taught (2026-11-07)

- **A class per section counts too much.** §5 was counted whole as self-description, and most of it
  was scope and the tables of what could refute the work: content. Only its closing status list was a
  recap. When only part of a section is the enemy, give that part its own heading (§5.1) and classify
  the heading; do not cut content to move a number.
- **Report a drop split by its cause.** 33.1 % → 18.2 % was 8.8 points of reclassification and about
  6 points of real cuts. A number that falls by redefinition is not a cut.
- **Cutting a section moves its first mentions.** §6.4 held the body's only mention of Proposición 6;
  after the move its first citation sat in K.5, ahead of its statement in K.6. Run
  `tests/test_paper_readability.py` (the forward-citation guard) after every cut, and fix the citation
  where it is, with a pointer.
- **A moved section keeps its anchor; a new subsection gets one from the builder.** Move the
  `<!-- id: … -->` line with the heading, so NUCLEO, MAPA and the reading guide follow it. Run
  `analysis/build_result_registry.py` twice: the second `--check` must be clean.
- **A summary holds first mentions; the cut moves them.** Rewriting §6.1 (2,828 → 1,263 words) left
  eleven results first met somewhere without their appendix, and four first cited in an appendix
  ahead of their statement. Two guards caught it:
  `test_first_body_mention_of_an_appendix_result_names_the_appendix` and
  `test_appendix_forward_citations_carry_a_pointer`. Give each result its own pointer where it is now
  first met. One pointer for a group of results stated in different appendices fails, and should.
- **Guards anchored to the cut text move with it.** The E.3 census check read §6.1, and a
  non-vacuity probe used a live sentence of §6.1. Retarget the first to wherever the census lives,
  with the numbers still checked against the tables. Make the second synthetic: inject the defect as
  a sentence of its own, which no edit of the paper can remove.
- **Keep every citation once.** Mertikopoulos et al. and Pustejovsky had no other mention in the
  text. Grep each name before cutting the sentence that carries it.
- **Navigation goes to the appendix that holds it.** §6.4, the verification coverage, became
  Apéndice O.1. It was not deleted, because a referee reads it.

## 4. Rules that are not negotiable

- **`manuscript/paper.md` changes only with the author's sign-off in that turn.** Propose the cuts as a
  list with their word counts and destinations, then cut.
- **Never chop an argument into bullets to make it look shorter** (STYLE_GUIDE §XXIII). A cut removes words;
  it does not reformat them.
- **Never cut what the door needs.** The roots go back in the space the cut frees (estrategia §10, weight
  rule 1). A shorter door with no roots is a second failure, not a fix.
- **Reviews are historical records** (`reviews/`, `manuscript/review-*.md`): never cut there.

## 5. The target

The first draft's door said the thesis in about 150 words and its scope in one paragraph. The goal in
estrategia §10 is under 15 % of the body. Each round reports the number before and after, and the
ceiling it set.
