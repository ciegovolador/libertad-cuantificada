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
| 07-03, the synthesis | `git show ae06e4f:manuscript/paper.md`, **whole** (5,628 words, appendices A–C included) | life as a sequence, «seguir jugando»; the automaton as a person; the environment that plays its own game; irreducibility as no-introspection |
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
§5, §6.1, §6.3, §6.4) was 33 %; after the first cut, the same day, it is §5.1 and §6.1. Both are true, and only the second is the enemy. The abstract and §1 are
the door, which has to carry the roots, and related work is about others. The classes live in
`SECTION_CLASS`, and a new body section must be classified there or the guard fails.

**Validate every marker on a hand-read sample** (`three-findings-were-detector-artifacts`). The first
markers read «la libertad se mide» as the whole `medir` root and «seguir siendo uno mismo» as
`seguir-jugando`. A root with two halves needs both markers, and the detector is checked on the first
draft in `test_the_root_detector_is_not_vacuous`.

## 3b. Presence is not weight; measure the noise too

On 2026-11-12, with 7/7 roots at the door, a second pass still found the essence buried. The root
markers count **presence**. Meanwhile:
- 55 % of the abstract was the second thread;
- none of the three results it called new was about freedom;
- the body's prose had doubled its long sentences and tripled its pointers since the first draft.

`prose_noise` (in the same script) measures five numbers against the first draft: words per
sentence, % of sentences over 40 words, pointers and meta-talk per thousand words, and the abstract's
length. `NOISE_CEILING` holds them.

For the door, also count **words per thread**, not only which roots appear. Self-description inside
the door and the core escapes `SECTION_CLASS`, which classifies whole sections. `meta_por_mil` per
section finds it: §1 had 15.7 per thousand, against 1.1 in the first draft.

Validate the splitter on a hand-read sample first: tables and quoted statements are not sentences.
And never propose merging or cutting a second-thread volume to raise the root share. The volumes were
split for a reason, and the second thread is named, not cut.

**Measure every layer, not the one you were looking at.** `prose_noise` measured only the body. On
2026-11-13 the body was below the first draft's sentence length, while the appendices, 80 % of the
paper, were at 40.6 words per sentence and 41.6 % over 40, and nothing failed. `layer_noise` measures
any text paragraph by paragraph, and the appendices and the series have their own ceilings. When a
new layer appears (a divulgation post, a lab text), give it its ceiling in the same change.

## 3c. Read all, by relay: presence, weight, work

A measurement sees presence and weight. Only reading everything sees **work**: which result uses each
root. On 2026-11-12 the third pass read all 7,841 lines and the nine volumes. Thirteen parallel readers
worked from one brief, `reviews/division/esencia-lectura-2026-11-12/README.md`, which is reusable. It
found what no detector had:
- the theorem that ties the two freedoms ($\gamma R_0^2$) lived only in the open-problems list;
- the *glider* had two incompatible readings and no result;
- K.11 promised a measurement with no estimator;
- §7 ended on rules, not on freedom.

How to run it:
- cut the text at section boundaries into chunks of about 10k words;
- give every reader the origin, the abstract and §1, and the same eight questions;
- have each reader note every claim **with its hypotheses**, so the synthesis can find repetition
  across chunks;
- verify each finding the plan rests on against the text, and mark it «(verificado)»; the rest keeps
  its chunk number;
- treat cut totals as upper bounds: two readers can cut the same claim at different sites.

A proved fact in Apéndice N or O with no numbered home is a buried result
(`PROVED_IN_OPEN_PROBLEMS_CEILING`).
The ledger guard only sees rows. A fact proved in Coq with **no** row escapes it: Observación 25
lived only in N.10 as «eso es lo mecanizado». So every mechanization claim inside Apéndice N must
name its result (`test_mechanization_claims_in_the_open_problems_name_their_result`). And «está
mecanizada» placed after a textbook identity can credit the wrong object, as N.11 did with Parseval.
Name the result whose file proves it.

## 3d. Applying a relay's cuts

A reader's cut proposal is a hypothesis about the text. On 2026-11-12, two of the first three
proposals checked were wrong: one said a passage had a copy in `sources/`, and it had none; one said a
passage served neither thread, and it was a counterexample used elsewhere. So the cuts are applied by a
second pass, `reviews/division/esencia-lectura-2026-11-12/APLICAR.md`. For each proposal it:
- finds the passage by its text;
- reads it with its neighbours;
- greps its uses and the other homes of its claims;
- logs «aplicado / movido / rechazado / diferido» with the reason.

Paper chunks go one agent at a time, because concurrent edits to one file clobber each other.
Volumes, which are separate files, can run in parallel.

After each chunk, run **every** test that reads the paper, not a hand-picked list:
`pytest $(grep -lE "paper\.md|PAPER" tests/test_*.py)`. That is about 300 tests, which run in 16 seconds.
On 2026-11-13 a short list let two guarded cuts through, a scope qualifier and a counted sentence,
and only the 90-minute suite found them.

After all chunks, check across them: every `$…$` formula and every number of the pre-cut copy must
still be in the paper, verbatim or in another notation. That check catches a claim cut in chunk A
because it lived in chunk B, when chunk B cut that home too.

## 3e. Idea by idea, not only root by root

The roots say what the work is about, and the origin also says many smaller things. On 2026-11-13, after
four passes on the roots, a ledger of 51 ideas from the first draft, its session and the 07-03 and 07-09
doors found two that no pass had seen:
- the field's subjectivity, «el mismo entorno con distinta persona da un campo distinto», the content
  of $B=f(P,E)$, absent from the series;
- Lewin's quasi-stationary equilibrium, the origin of the second freedom, absent from the volume of the
  second freedom.

The ledger lives in `ORIGIN_IDEAS` (`analysis/essence_check.py`). An idea may leave the paper only with
its reason and its commit in `ORIGIN_IDEAS_REMOVED`. Check each pattern by hand: three of the first ones
missed text that was there. When a new pass reads the origin, add the ideas it finds to the list.

## 3f. The proof may already say it: read the theorem for the origin's sentence

On 2026-11-25 the eighth pass read the 07-03 synthesis whole for the first time, and five readers found
one mechanism in five places. The theorems prove sentences of the origin, and the text no longer says
so where they are:
- Observación 25 proves the first draft's hinge, «the environment's pull *is* the reaction curve», and
  §3.1 opened by calling the two «independent axes»;
- Proposición 24 proves Lewin's quasi-stationary equilibrium, and Lewin was not named;
- Observación 13 proves «keep playing = keep the reachable behaviours open», and its reading was silent.

So, for each sentence of the origin, grep the results that could prove it, and read their statements. A
theorem that proves it gets one sentence next to it, labelled as a reading. Measure the symptom per
chunk: «Lewin» fell from 15 in the body to 0 in the second half of K, while «Apéndice O» rose to 31.
The text talked more about where things are proved than about what they prove.

**Hand-read every match of `ORIGIN_IDEAS`, and register the decoy.** Three session ideas «were present»
for two weeks because their patterns matched other text: LifeGPT's «96 cabezas», «diferenciación
automática» and *life2vec*'s «enmascarado». A pattern is a claim about the text, like a Coq name. Print
the context of each match. When a pattern hits the wrong text, tighten it and add the wrong text to
`ORIGIN_IDEAS_DECOYS`, where `test_origin_idea_patterns_miss_their_decoys` keeps it out.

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

## 5b. A root can be false in today's theory: test it before restoring it

The origin's image of Lewin's cycle, «unfreeze → move → refreeze = lower the norm, let the game run,
raise it», was tested against the current theory before it went back in (2026-11-07). The reading
failed in both models, but not Lewin's cycle itself. In these models the norm has no content, so they
cannot represent his refreeze, where the new content becomes the norm. A newcomer read of the
volume caught the overstatement (2026-11-12). The failures:
- in the $R_0$ instrument the crossing is transcritical and has no memory, so raising the norm again
  dissolves the adopted culture;
- in the self-distillation of §2.2 the fixed point does not depend on the rigidity.

What held was narrower, and was mechanized as Observación 21: a culture lasts as long as the identity
that transmits it beats the norm. Restore what holds, label it as a reading, and say what failed. A
root is the origin's question, not a promise that its first answer was right
(`mechanizing-is-a-test-of-the-claim`).

**A root volume must still obey the series rules.** The identity-and-culture volume builds on
volumes 2 and 5, never on its predecessor, so every placement needs a second seam. That is the
author's decision about the series. Do not fake a dependency by naming the previous volume. The author
chose the second seam on 2026-11-12 (`MAX_SEAMS = 2`, reason written in `tests/test_series_volumes.py`).
**Inserting a volume renumbers the series**, and what has to move is listed here:
- the file names and each `series:` line;
- every «volumen N» inside the volumes;
- the number-keyed registries (`REGISTRY`, `TERMS`, `BRIDGES`, `SEAMS`);
- `sw_template.js`, `VOLUME_LABS` and `VOLUME_CARRIES`;
- the README's hand-numbered list, and «N volúmenes» in CITATION and `.zenodo.json`.

The ids keep every citation outside the volumes. The builder removes pages under old names.
Transform the `series:` line once: a general «volumen N» pattern already catches it.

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
