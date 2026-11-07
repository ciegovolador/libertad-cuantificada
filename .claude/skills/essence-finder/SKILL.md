---
name: essence-finder
description: Anti-drift check against the roots of the work — use when the user says some variant of "I feel we lost something", "read the first version again", "what is the essence of this work", "are we drifting away", "return to the roots", "compare with the original", "is the main thing still the main thing", or at the start of an edition and after every committee round. Compares the origin (the 2026-07-02 session note and first draft, the 07-03 and 07-09 versions) with the current paper and series, measures where each root lives and what each part weighs, and proposes how to reorder the weight. Distinct from `editorial-review` (judges a piece for a reader) and `deep-review-pass` (coherence and style): this one asks whether the whole still says what it was born to say.
---

# Essence finder

On 2026-11-07 the author said «siento que perdimos algo, como Lewin». Every guard passed. The proofs had
kept the first draft's ideas and strengthened them, and still the front had lost them. Lewin, the subject
of the first sentence on 2026-07-02, appeared zero times in the eight volumes. The experiment the project
began with (identity against culture, $R_0$) had no volume. The text whose subject is the text had grown
to a third of the body. Each guard checked a piece against the layer below. None checked the whole
against its origin. This skill is that check. The finding is `reviews/division/la-esencia-2026-11-07.md`;
the roots, their map to volumes and the weight rules are estrategia editorial §10.

## 1. Read the origin first, whole, before the current text

The origin is short; read it entirely, never by grep:

| Source | How to get it | What it holds |
|---|---|---|
| the session the work came from | `git show af11d5a:sources/lewin-former-session.md` | Lewin → attention; identity and culture as two self-distillations; socialization, leadership, the unfreeze cycle |
| the pursuit problem | `git show af11d5a:sources/problema-persecucion-destino-movil.md`, §1, §3.4, §6 | the moving goal; «cambiar el juego»; «perturbar para diagnosticar» |
| the first draft, 2,255 words | `git show af11d5a:manuscript/paper.md` | the seven roots in their first words |
| 07-03, the synthesis | `git show ae06e4f:manuscript/paper.md`, abstract and §1 | life as a sequence, «seguir jugando»; the automaton as a person |
| 07-09, the first long version | `git show 2ab3148:manuscript/paper.md`, abstract and §1.1 | Lewin as the subject of the bridge; the first technical drift |

Reading the current text first anchors you to it, and then the origin reads as a rough draft of it.

## 2. Name the roots in the origin's words, then compare

The seven roots are in estrategia §10 and in `ROOTS` of `analysis/essence_check.py`. Re-derive them from
the origin anyway. A root you cannot find in the origin is not a root. An idea of the origin missing
from the list is a finding. For each root, record three things:
1. where it is in the paper: at the door (abstract and §1), in the body, or only in an appendix;
2. which volume carries it, with its own words and not only its mathematics;
3. what form it has today: kept, strengthened, transformed, inverted, buried or lost.

**Find out when it changed before calling it lost.** `git log --follow -- manuscript/paper.md` and a
count per commit find the day. On 2026-11-07 the unfreeze cycle looked lost, but it had been transformed
on day one into Lewin's quasi-stationary equilibrium, which grew into the second freedom. Only its image
had gone.

## 3. Measure the weight

```
python3 analysis/essence_check.py          # roots per layer, body by class, series by root
python3 analysis/essence_check.py --json   # to compare with a previous run
```

**Define each class before quoting a percentage.** The 2026-11-07 review first said «51 % del cuerpo
habla del texto», counting the abstract, §1, related work and the conclusion. The narrow class (§1.1,
§5, §6.1, §6.3, §6.4) is 33 %. Both are true, and only the second is the enemy. The abstract and §1 are
the door, which has to carry the roots, and related work is about others. The classes live in
`SECTION_CLASS`, and a new body section must be classified there or the guard fails.

**Validate every marker on a hand-read sample** (`three-findings-were-detector-artifacts`). The first
markers read «la libertad se mide» as the whole `medir` root and «seguir siendo uno mismo» as
`seguir-jugando`. A root with two halves needs both markers, and the detector is checked on the first
draft in `test_the_root_detector_is_not_vacuous`.

## 4. Diagnose the mechanism, not only the symptom

Four mechanisms were measured on 2026-11-07, and each has a rule in estrategia §10:
- **The bridge turned around.** «Lewin produces attention» became «attention models the person». Read
  the first sentence of the abstract for its subject.
- **The tool of the moment took the door.** In July the slow game led the abstract and was 38 % of the
  body; in October Boolean analysis entered the title and four volumes. The hardest result to prove is
  not therefore the most important one.
- **Rigor moved the readings instead of labelling them.** Socialization, culture, life and «cambiar el
  juego» are readings; label them (STYLE_GUIDE §IX-bis) and keep them at the door. Do not send them to
  an appendix.
- **Self-description grows unless something cuts it**: 5 % → 22 % → 33 % of the body. That is the job
  of `self-description-cutter`.

## 5. Reorder the weight: the main thing is the main thing

Proposals, ranked by how much essence each returns per word changed. Each one names the root it serves:
- the door first: one sentence that puts a root back in the abstract beats a new appendix;
- a root with no volume gets one, placed by its dependencies (`tests/test_series_volumes.py`);
- a root whose volume carries only its mathematics gets its image back, as one sentence in that volume;
- the second thread is named as the second thread, never cut to make room.

Paper edits need the author's sign-off in that turn. Volume and README edits follow the voice rules
(STYLE_GUIDE §XXIV–§XXV).

## 6. Persist, so the finding is not lost

- **The review** goes in `reviews/division/`, stating its coverage: what was read whole, what by parts.
- **The plan** goes in `reviews/division/plan-esencia-*.md`, one item per finding, each with its root,
  owner, guard and status, plus a line in `TODOS.md`.
- **When a change earns it, move the bounds in `tests/test_essence.py` in the same change**: the
  ceilings down, the floors up. Never move a bound the other way to make a change pass.
- **A new root** is decided by the author. It goes into estrategia §10, `ROOTS`, `VOLUME_CARRIES` and the
  guard's non-vacuity check, in the same change.

## Cadence

Whatever this skill writes keeps STYLE_GUIDE §XXIII: one claim per sentence, about twenty words. A
paragraph stays under 120 words, at most four paragraphs come before a break, and each section closes on
what changed for the reader.
