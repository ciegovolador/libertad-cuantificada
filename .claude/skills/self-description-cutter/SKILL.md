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

The sections counted are in `SECTION_CLASS` (§1.1, §5, §6.1, §6.3 and §6.4 on 2026-11-07).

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
5. **Lower `SELF_DESCRIPTION_CEILING` in `tests/test_essence.py` to the new value, in the same change.**
   A cut that does not lower the ceiling can come back.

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
