---
name: editorial-review
description: Publisher's review for the WRITING stage — turning the monograph `manuscript/paper.md` into self-contained pieces for different readers (a short foundational paper, a concept essay, a technical note, a popular book). Use when the user says some variant of "review it like a publisher / editorial house", "would Nature / Springer / O'Reilly / Random House / Planeta / Siglo XXI take this", "make it like Taleb's Incerto / Wolfram / Ciencia que ladra / Matemática… ¿estás ahí?", "write the foundational one", "is this extract ready", or asks for a pitch, comps, an editorial letter or a reader report on an extract in `manuscript/`. Distinct from `deep-review-pass` (coherence and style of the monograph itself) and `full-project-audit` (new connections): this one asks whether a piece has a reader, a shelf and a promise it keeps.
---

# Editorial review

The project's math is mostly settled and recorded (Apéndice O, `sources/coq-verification-table.md`).
What is not settled is **who reads what**. `manuscript/paper.md` grew from a 2,006-word first
draft to about 106k words with its numbered results, and seven split proposals stalled because
nobody chose the lead piece (`reviews/division/README.md`). The strategy in force is
`reviews/division/estrategia-editorial-2026-11-06.md` (author, 2026-11-06). Everything is published
online and in print: the GitHub repo, the project's site and PDFs. The volumes are the
foundational papers for a general public. The paper is for academia, and it is where a reader goes to
refute what the series says, so every volume claim must exist in the paper with the same hypotheses.
The layers are four (author, 2026-11-06; README «Las capas», STYLE_GUIDE §XXV): divulgation
(posts, not yet written) → introductory (the volumes) → academic (the paper) → hard data (Coq and
code). Each layer cites only the one right below and never one above, as in layered software; every
lab belongs to one layer, and the voice follows the layer. The format follows the HoTT book: one source, tagged editions, errata per
edition, print on demand. The alignment follows Tao's blueprint: each volume closes with a generated
«En el paper» section (claim → paper result id → Apéndice O mark; the Coq theorem is one layer
further down, in Apéndice O). The volume order
and format are in `reviews/division/plan-volumenes-2026-10-30.md`. This skill is the desk that judges
each piece of that plan the way a publishing house would, before and after it is written.

Read STYLE_GUIDE §VI (crossover groundbreakers) and §VII (layers, not dilution) first. This
skill does not repeat them; it applies them per piece and per house.

## 0. The roots: what every piece serves

Before the shelf, the roots. The work was born on 2026-07-02 with seven ideas, and estrategia
editorial §10 lists them, with the volume that carries each one and the four weight rules:
- `lewin`: behaviour is a person reading their environment, $B=f(P,E)$; formalized, it is attention, and
  Lewin is the subject;
- `respuesta`: the environment is a second player, and freedom is its response, $1-\gamma$;
- `medir`: freedom is measured, not felt, and measuring costs; if the field is captive, change the game;
- `seguir-jugando`: life is a sequence between birth and death, and the goal is to keep playing;
- `identidad-cultura`: identity and culture are two self-distillations, $R_0$ separates socialization
  from leadership;
- `patron-persona`: a glider is a person who stays themselves while moving;
- `cierre`: free is the one whose effort the field does not cancel, and who can keep playing.

For every piece, say which root it serves and whether its door says so in the root's own words. A piece
that serves none is the second thread (volumes 3–8 today), and it is presented as such, never as the
thesis. On 2026-11-07 every desk of this skill had passed while Lewin appeared zero times in the series:
the desks judged pieces, and nobody judged the whole against its origin. That check is the
`essence-finder` skill, with the guard `tests/test_essence.py`. Its enemy, the text that describes the
text, is the `self-description-cutter` skill.

## 1. Name the shelf before reading a line

A piece without a shelf gets reviewed against everything and fails everything. Fill this in
first, in the review's opening lines:

- **The reader**, in one sentence, with what they already know («a second-year ML PhD who knows
  softmax and has never seen a Lyapunov function»).
- **The house and the line** it is written for (table below), and the second-choice house.
- **The promise**: what the reader can do or believe after the last page that they could not
  before. One sentence. If it takes two, there are two pieces.
- **Two or three comps**: published works that sit on the same shelf, used to set length,
  register and how much the reader is trusted. Name real works only; check any date or
  publisher you are not sure of rather than recalling it.

| Lens | The reader | What the house buys | What it cuts first | This project's candidate |
|---|---|---|---|---|
| ***Nature* / *PNAS* / *Science*** | any scientist, outside the field | one finding of broad consequence, its evidence, and why it matters, in the first paragraph | derivations, side threads, every second result | the foundational volume, [volumen 7, *Empujar una regla*][v:8b1b0f28], or Proposición 24's iff with its delta against Ramsauer et al. (2020); the 2026-11-06 committee found the cube results shrinkable to exponential-family identities, so lead with the iff |
| **Springer monograph / lecture notes** | a specialist who will check every line | completeness, reference value, a stable numbering | rhetoric, readings, anything unproved presented as proved | the slow game (Teorema 1) as a monograph; `paper.md` itself |
| **O'Reilly** | a practitioner who learns by running things | runnable examples and a path from zero to working | history, philosophy, proofs that don't change what the reader does | the labs and jsCoq as "attention dynamics, hands-on" |
| **Random House trade nonfiction** (Taleb's *Incerto*) | an educated general reader | one idea pushed hard, a voice, stories, aphorisms that can be quoted | hedges, notation, "on the other hand" | the volumes as the popular layer; there is no separate concept essay (the title went to [volumen 1, *La libertad no se siente; se mide*][v:dee69cb0]). Voice ruled 2026-11-06: third person (STYLE_GUIDE §XXIV); readability comes from the Paenza and context tests, not from the pronoun |
| **Planeta (Spanish-language trade)** | the same reader, in Spanish | the same, with local references and no translated-English cadence | the same | the volumes in Spanish, third person |
| **Santillana (educational)** | a secondary-school teacher and student | one concept per lesson, exercises, nothing the curriculum can't hold | everything above the level | a classroom unit: "measure your freedom by pushing" |
| **Siglo XXI, *Ciencia que ladra*** (dir. Diego Golombek); Paenza, *Matemática… ¿estás ahí?* | a curious Argentine reader, no prerequisites | short books, humor, rioplatense voice, a puzzle or a story per chapter, the math done in front of the reader | anything that needs a blackboard to follow | a short book in Spanish: cellular automata as attention, freedom as a slope |
| **The field-manual series** (Pascal Finette, *Built for Turbulence*; vol. 1 *OUTLEARN*, 2026, be radical; rdcl.is/outlearn) | — (a format, not a reader) | short volumes («shorter than a flight»), each chapter closing on what the reader can now do | any section that ends on a caveat | **the format and essence of every volume, never its content** (author, 2026-10-30): short, one sitting, each section closing on what changed for the reader. There is no field-manual volume |
| **The outsider series** (Wolfram, *A New Kind of Science*; Taleb's *Incerto*) | readers outside academia who will follow an author | a body of work with one worldview, each volume standing alone | — they keep everything, which is the risk (§4) | the series as a whole |
| **Pearl's layers** (*The Book of Why*, 2018; *Causal Inference in Statistics: A Primer*, 2016; *Causality*, 2000/2009) | — (a structure, not a reader) | one theory told at several depths that never contradict each other | — | **the idea behind the four layers** (author, 2026-11-06): divulgation → introductory (volumes, the Primer's level) → academic (paper) → hard data (Coq, code); labs belong to a layer, they are not one. §5c |
| **The HoTT book** (GitHub HoTT/book, CC BY-SA, free PDF, print on demand at Lulu, Coq library) and **Tao's PFR blueprint** (informal statements linked to Lean, generated dependency graph) | — (a format, not a reader) | one source for web, PDF and print; tagged editions with errata; every human-readable claim linked to its formal one | — | **the format and the alignment of every piece**: §5b (the «Dónde refutarlo» table) and §6c (editions) |

## 2. The acquisitions read: would this house sign it?

Answer in this order, briefly:

1. **The hook.** The first sentence a reader sees. Is it a plain question or an image with no
   symbol (Turing: «¿Pueden pensar las máquinas?»; this project's first draft: «¿Puede definirse
   la libertad con precisión, y no sólo invocarse?»)?
2. **What is new, said in one sentence a referee cannot shrink.** "Softmax is the gradient of
   log-sum-exp" is folklore. "The sign of the query–value loop decides global stability, if and
   only if" is a result. Check novelty against the literature with real identifiers before
   writing it down (`example-lit-synthesis`); never recall a citation.
3. **Why this author.** An outsider's credential is not an affiliation but something the reader
   can check. Here that is the Coq ledger: every claim a reader can re-run. Say so once, in the
   front matter, and never make it the subject of the body.
4. **Length against the shelf.** Measure it (words, numbered results, sentences over 40 words,
   cross-references per paragraph) and compare it with the comps, not with the monograph.
5. **Verdict**: sign / revise and resubmit / decline here, try that other house. Give the
   reason in one paragraph.

## 3. The developmental edit: the structure letter

- **One idea per piece, one job per section.** Each piece states its thesis within its first
  150 words and keeps one promise. Material that serves another promise goes to the piece that
  owns it, cited by registry id, never summarized back in (STYLE_GUIDE §XVIII).
- **Self-contained means it restates, it doesn't point.** Every definition the piece uses is
  written in the piece. "See Part 0" is allowed for a result the piece only mentions, never for
  one it relies on.
- **The arc.** Question → why the everyday answer fails → the one move → what follows → what it
  does not claim. Each section opens with a plain anchor before its first symbol (STYLE_GUIDE
  §VII, layer 1).
- **The series test: linear and self-contained at once** (author, 2026-10-30, replacing «any
  order»). The reading order is the numbering and the writing order. Each volume adds one new
  concept to the previous one, opens with «De dónde viene» (what the previous volume left, and
  that this one reads alone), restates every definition it uses, and closes with «Lo que sigue».
  Order volumes by the concepts they introduce, cheapest first: the first numbering put a volume
  that introduces attention, the cube and Fourier at once before the one that introduces a single
  slope. Never write a volume before the ones it follows; `tests/test_series_volumes.py` fails
  on a gap in the numbering.
  **Read the series in order, not only each volume.** 2026-10-31, every volume had passed its
  own newcomer and referee reads, and one reader going 1 → 6 still found the cost in the
  sequence: ρ meant a contraction factor, then tanh t, then a contraction factor again; φ was the
  free energy in [volumen 6, *La atención tiene energía libre*][v:e4265d85] and the rule in [volumen 7, *Empujar una regla*][v:8b1b0f28]; «brecha» was bold-defined twice with different
  objects; [volumen 2, *Seguir siendo uno mismo*][v:5e21a45c] defined the automaton two volumes before it was used, and [volumen 7, *Empujar una regla*][v:8b1b0f28] used it
  without defining it; the sixth volume of that day carried five new concepts and was split into
  [volumen 4, *La carrera de las reglas*][v:90e04893] and [volumen 5, *La Reina Roja de las reglas*][v:ef502799]. After each new volume,
  run one in-order read of the whole series in a separate agent (symbols, names, openings against
  closings, concepts used before they are introduced, running examples that restart). Register
  every Greek symbol a new volume uses in `tests/test_series_symbols.py`, with its meaning; a
  symbol with two meanings must not appear in consecutive volumes. A volume that adds more than
  one concept, or runs well past the others' length, is two volumes.
  **Naming the previous volume is not depending on it.** Later on 2026-10-31 a second in-order
  read found the series was a tree walked depth-first: [volumen 4, *La carrera de las reglas*][v:90e04893] opened by naming the
  volume before it (then the attention-and-automata volume) while its body used only the game of
  [volumen 2, *Seguir siendo uno mismo*][v:5e21a45c], and «regla» changed meaning at that seam. Every guard of the day passed, because they
  checked the transition sentence. Before fixing an order, draw the dependency graph from what each
  body actually uses, not from «De dónde viene»; order by it, cheapest concept first; and when two
  threads must merge, name the one seam. `tests/test_series_volumes.py` now checks the body
  (`SEAMS`, at most one). Moving a section to the volume that owns its concept is part of the same
  fix: [volumen 7, *Empujar una regla*][v:8b1b0f28] carried the survival question that is [volumen 8, *Reglas que sobreviven al calor*][v:46cbea25]'s title.
  **Words drift too, not only symbols.** A third read the same day found «lectura», «margen»,
  «regla» and «conducta» each meaning two or three things across consecutive volumes; the symbol
  and bold-term guards could not see plain words. Register each technical word per volume in
  `TERMS` (`tests/test_series_symbols.py`); a change between consecutive volumes needs a bridge
  sentence, listed in `BRIDGES`, and the bridge must be true of both volumes (the first one for
  «regla» contradicted the earlier volume). Run the in-order read and a no-context newcomer read
  **in parallel**: the first finds sequence cost, the second finds what a volume relies on without
  restating (θ̇, «lazo», «regla 90» were defined in no volume that used them).
  **Length is measured, not eyeballed.** «Runs well past the others' length» had no number, and a
  volume grew to 2,898 words with four ideas while every other guard passed. `MAX_WORDS` in
  `tests/test_series_volumes.py` fails it; split by the concept each half carries (rounding vs. the
  weight itself), have the new half restate what it uses, and move every outside note that cited
  the moved material to the new volume's id: an id keeps a citation from pointing at another
  volume, not at another section.
  **Outside the volumes, cite a volume by its id, never by its number.** Each volume carries
  `id: <uuid>`; notes write `[volumen N, *Título*][v:<8 hex>]` and `analysis/volume_refs.py`
  regenerates the label and the link. After the two renumberings of 2026-10-30/31 this skill, the
  Coq summary, two test docstrings and the memory still said «volume 2» for what had become
  [volumen 1, *La libertad no se siente; se mide*][v:dee69cb0]; the number existed, with other content. A new volume gets its `id:`
  when it is created.
  **A rename is an edit to formulas: check that it compiles.** Renaming φ to F by substitution left
  `\dotF`, which does not exist; `KNOWN_COMMANDS` in `tests/test_series_symbols.py` now fails on
  a glued or unknown command. After any symbol rename, rerun that test and the in-order read.
- **The field-manual test (*Built for Turbulence*).** Each section ends on what the reader can
  now do, measure or stop assuming, never on the last caveat; a volume is short enough to read
  in one sitting. A section whose last sentence is a scope limit fails it: move the limit into
  «Alcance» and close on the consequence.
- **The context test (a reader with no project context).** 2026-10-30, the first draft of
  [volumen 7, *Empujar una regla*][v:8b1b0f28] was correct, short and in the right tone, and a reader without context could not say
  what it was about after the abstract. The fixes, now a checklist for every volume:
  1. the abstract opens with the hook in plain words and uses none of the project's vocabulary
     (virtud, consulta, operador de ruido) before defining it; it counts its results right;
  2. one name per object across the volume (consulta, clave, valor), with one sentence mapping
     the monograph's names (necesidad, condición, virtud) to them;
  3. a running example with small numbers, introduced early and used in every section (three
     cells, the eight corners of a cube, majority and rule 90; then «la Vida es lo mismo con
     nueve celdas»);
  4. one plain sentence of intuition before each formula (the weights: «más peso a lo que más
     se parece»; the factorization: «los bits son monedas independientes»);
  5. the elementary form of each definition before the general one (the discrete derivative as
     a difference, then in Fourier);
  6. no notation that collides with the volume's own symbols ($\mathsf N_\rho$, not $T_\rho$,
     next to a temperature $T$);
  7. the title's promise checked against what the text does («empujar una regla» moves what
     the rule reads, with the rule fixed: say so in the abstract);
  8. every scope sentence keeps its quantifier («falla en algún vecindario», not «en los»).
  Run the newcomer read in a separate agent with no project context, as two readers (secondary
  school; a scientist from another field), before calling a volume done.
  **Every guard passing is not a newcomer read.** 2026-11-12, [volumen 3, *Identidad y cultura*][v:7c108629] passed the whole
  suite, and a fresh reader found 13 defects, five of them high:
  - its clock example ran backwards: with double steps the rates per unit time double, they do not halve;
  - «norma» named two objects;
  - it claimed to refute Lewin with a model that cannot represent his refreeze: the norm only dissolves and has
    no content. **A model refutes only what it can represent**, so scope every «refutes» to the model's objects;
  - it used $\dot c$, «estable» and ⊢ undefined;
  - it reused $u$ and $m$ with the meanings of the volume before.
  The Latin-letter clash is now a guard (`LATIN_SHARED_BASELINE` in `tests/test_series_symbols.py`); the other
  findings are not mechanizable, which is why the read is mandatory. Check every worked example by computing
  it, and every new stability claim against a theorem (the volume's «es la que queda» needed
  `culture_multiplier_stable`, proved the same day). After fixing, sweep the claim's other surfaces: the
  CHANGELOG still carried the Lewin overclaim after the volume had dropped it.
  **The academic pieces need it too** (2026-11-19, `reviews/division/lecturas-edicion-1-2026-11-14/`). Thirteen
  readers, newcomer plus hostile referee, found 11 high defects with the suite green. Most were a formula true only
  under a condition the original statement never wrote: a step size, fixed regions, a coordinate order, ODE versus
  map. One hid behind a Coq `Definition` that named the rate «margin», so the theorem was true of the wrong
  object. Ask each reader, for every closed formula, for which parameter values it fails. When a `.v` name carries
  a paper word, unfold the paper's definition of that word and compare. Run the readers a few at a time: thirteen
  in parallel hit the usage limit twice before any wrote a file.
- **The Paenza test for a popular piece.** Can a reader with no math follow every step on a
  bus, with the author doing the computation in front of them? A chapter that needs a
  blackboard is in the wrong book.

## 4. The outsider desk: what gets this kind of work dismissed

Outsider works that became fundamental shared one thing: a reader could check them. Outsider
works that were dismissed shared other things, and both of the well-known cases are close to
this project:

- **Wolfram, *A New Kind of Science* (2002).** Reviewers objected mainly to under-credited prior
  work and to claims of scope larger than what was shown, more than to the computations. This
  project has a cellular-automaton thread: every piece that touches it credits the prior work
  by name and identifier (Weinberger–Shayevitz for Corolario 6, the Boolean analysis
  literature for the noise operator) and states the classification it does **not** have.
- **Grand-unification register.** A piece that says it explains freedom, culture, brains and
  transformers at once reads as a manifesto. Each piece claims its own result; the series
  claims the connection, once, in the README thesis (estrategia §9), as a reading (STYLE_GUIDE §IX-bis: name
  what is not proved, don't grade what is).
- **Taleb's register is a voice, not a license.** Aphorisms are welcome («La libertad no se
  siente; se mide»), and each one is backed by the result that proves it. An aphorism with no
  result behind it is cut.
- **Recovering an early voice brings back its errors.** The first draft's tone is the target;
  fourteen of its claims were later corrected (the list is in the 2026-10-30 review, §4). Check
  each piece against that list and against `RETIRED` / `RESTATEMENTS` in the guards.

## 5. The rigor desk (Nature/Springer referee)

- Every claim in the piece maps to a result id whose Apéndice O mark is ⊢, or is labeled as a
  reading, a conjecture or open, in the piece itself. A piece meant to be "bulletproof" contains
  no ◐ or ∅ link in the dependency closure of its main claim.
- Every hypothesis of the main theorem appears in the statement, with its first-use gloss. A
  hypothesis that restricts Definitions 1–2 (example: Proposición 24 needs the value to factor
  through the key) is the first thing the reader sees, not a footnote.
- If the paper and the proof disagree, mechanize, don't weaken (`attack-coq-gap`).
- Numbers and citations are re-checked against the live files and real identifiers, never
  copied from a previous review.
- **A cited theorem must prove the statement the text makes, with the same objects.**
  2026-10-30, a referee read of [volumen 1, *La libertad no se siente; se mide*][v:dee69cb0] found three gaps, each one a real paper claim:
  - the paper's Proposición 2 has measurement noise and an expectation, and its Coq was
    deterministic, so the ⊢ covered a weaker statement (now `Proposicion2NoisyProbe.v`, with an
    abstract linear expectation: no measure theory needed);
  - «exige $n$ sondeos» claimed a necessity that only a sufficiency backs, and the cited theorem
    was `apply Hpartial`, a restatement of its own hypothesis
    (`tests/test_coq_restated_hypotheses.py` now lists every such theorem);
  - Bresnahan (1982) identifies conduct through a demand **rotation**; the paper said shifts.
  So, for every row of a volume's verification table: read the Coq statement, check that the
  objects match (noise, expectation, quantifiers, necessity versus sufficiency), check that the
  proof is not a restated hypothesis, and check every prior-art summary against the source, not
  against the monograph's paraphrase of it.
- **Three more mismatches, from the referee reads of volumes 2 and 3 (2026-10-30):**
  - *the variable*: «ninguna trayectoria se acerca» was proved for the query $q=W_qp/T$, and the
    text said the state $p$. A theorem about a transformed quantity is not the statement about
    the original; a bridge file fixed it (`Proposicion24StateSpace.v`). Read which variable each
    cited theorem quantifies over;
  - *sufficient versus sharp*: a step threshold the theorem guarantees was shown as if it were
    the real limit, and in the example the real limit was four times larger. Say «garantiza» and,
    when the example allows it, show where the real limit is;
  - *the link sentence*: «De dónde viene» and «Lo que sigue» join two volumes, and a joining
    sentence carries the conditions of both ([volumen 6, *La atención tiene energía libre*][v:e4265d85] to [volumen 2, *Seguir siendo uno mismo*][v:5e21a45c] dropped the step condition). Rhetoric
    hides there too: «medir no pide sondear» was false, since a single displacement is a probe;
    say what the method needs (one displacement, a known rest point).
  Every number of a running example comes from a script, not from mental rounding: [volumen 6, *La atención tiene energía libre*][v:e4265d85]
  shipped 0,13 and 0,20 for 0,1249 and 0,1947.
- **A measurement and a theorem about it are two numbers; a step and a trajectory are two
  claims.** 2026-10-30, in what was then one volume and is now [volumen 8, *Reglas que sobreviven al calor*][v:46cbea25] (the rounded orbit)
  and [volumen 9, *El peso de la clave correcta*][v:94a8b2bf] (LifeGPT, the sampled sum), three findings of one kind:
  - the text called LifeGPT's measured half-weight crossing «the temperature the gap predicts»,
    while `melting_temperature` is only sufficient and sits below every measured crossing.
    Report the measured number as measured, the theorem's number as a safe region, and have the
    script emit both on the same cells (`guaranteed_T_median` and
    `guarantee_never_exceeds_melting` in `analysis/lifegpt_probe.py`, asserted in its test);
  - «the rounded orbit is exact at every step» was read off a one-step theorem, and no file
    proved it (`RoundedOrbitExact.v` now does, by induction). Every multi-step, «for all k» or
    «hoy y mañana» sentence needs its own table row;
  - «the maximum of the sum is 200» counted the k = 0 term, where both boards coincide. Before
    writing a «maximum possible», read the index range of the sum in the `.v` file.
  A per-head figure is a median when the script takes a median; say «la mediana».
  The same day, the abstract of what is now [volumen 5, *La Reina Roja de las reglas*][v:ef502799] said «el giro se acelera» near the fast layer's edge, true
  only when the two slopes share a sign, and the volume's own running example has opposite signs.
  Check every abstract and «Lo que cambia» sentence against the running example's parameters.
- **The running example obeys the definitions and keeps marginal apart from level.** The first
  version of [volumen 1, *La libertad no se siente; se mide*][v:dee69cb0] used a target with negative speed, which Definición 3 forbids, and called
  «cautiva» a target the runner reaches in 100 seconds. $\mathcal L$ is about the extra unit of
  effort, not about arrival. State the range where the example's curve holds, and say in one
  sentence what the quantity does not measure.
- **The title is a claim too.** The work is «Libertad cuantificada y reglas de autómatas»
  (fixed by the author, 2026-10-30, with no subtitle and, for now, no author line; pinned by
  `tests/test_front_door_docs.py`). A volume may carry its own title, never a subtitle on the work's. A piece that says two results tell one story must show they share an
  **instance**: the same keys, the same update map, compatible hypotheses. On 2026-10-30 the
  chosen foundational paper (Proposición 24) reached neither half of the title: its admissible
  keys exclude one-hot keys, its value-through-key hypothesis excludes every rule above Fourier
  degree 1, and the automaton's replacement update is not Definición 1's residual update. What
  the two halves do share is the read b(T), not the dynamics. Before choosing a piece's core,
  write the instance down and check each hypothesis against it
  (`reviews/division/editorial-serie-2026-10-30.md` §1).

## 5b. The alignment desk (Tao's blueprint): can the reader get from the volume to its refutation?

The paper is where the series is refuted (author, 2026-11-06), so a volume claim with no refutable
form in the paper is an unpublishable claim, however true. For every volume:

- **The table exists** since 2026-11-06: each volume closes on «En el paper», a table «Resultado |
  En el paper» that cites the paper by id, with label and mark refreshed by
  `analysis/donde_refutarlo.py` (guard `tests/test_series_refutation.py`). A row with no paper id fails
  the guard before the review. The volume names no Coq theorem: that is two layers down
  (STYLE_GUIDE §XXV).
- **Check each row, not only the label:** each claim stated as proved → the paper result (id from
  `manuscript/result-ids.json`) → its Apéndice O mark → and, one layer further down, the Coq theorem
  that row of Apéndice O names. A claim with no paper result, or a volume mark stronger than Apéndice
  O, is a high finding.
- **Compare the statements, not the labels.** Read the paper's statement and the Coq statement
  for each row: same objects, quantifiers and hypotheses. 2026-11-06: Observación 6 had lost the
  «at least two rule coordinates» the Coq file and the volume both state; the series had corrected
  it and the paper had not followed. A mismatch in either direction counts; fix the paper when the
  series is right, by mechanizing, never by weakening the volume.
- **Credit travels with the claim.** A result the paper credits to prior work is credited in the
  volume too, with the same identifier ([volumen 8, *Reglas que sobreviven al calor*][v:46cbea25] claimed two families the paper credits to
  Weinberger and Shayevitz).
- **Every proved-sounding sentence of the body, not only the table rows.** 2026-11-07 (committee,
  round 3): [volumen 1, *La libertad no se siente; se mide*][v:dee69cb0] closed a section on «repitiendo la medición» deciding the side
  of the edge, while the paper called consistency open and its table had no row for it. The table
  was clean because the claim never reached it. Read each «Lo que cambia para el lector» and each
  sentence with a verb of certainty, and check it has a row whose cited statement says it. The fix
  was a theorem (Corolario 8, mechanized), not a softer sentence.
- **The cited target is a numbered result.** The same round, [volumen 9, *El peso de la clave correcta*][v:94a8b2bf] cited an unnumbered
  paragraph of F.6.1: no label, no Apéndice O row, no mark. Number it in the paper (Observación 20),
  let `build_result_registry.py` write its anchor, and give it its Apéndice O row.
- **No reverse path.** The author ruled (2026-11-06) that the paper does not name the series
  (STYLE_GUIDE §XXV, guard `tests/test_layers.py`). A reverse link is a finding, not a fix to make.

## 5c. The layer desk (Pearl): does each piece know its layer?

- **The dependency rule** (STYLE_GUIDE §XXV): a piece cites only the layer right below its own and
  never one above. A volume citing a Coq theorem, or the paper naming the series, is a finding.
- **A sentence that crosses layers uses each word in the lower layer's sense** (2026-11-07). The
  README thesis said «la derivada del acoplamiento», and in volumes 1–2 «acoplamiento» is γ, so the
  sentence read as a second derivative. Before proposing a word for the thesis or a summary, check
  `TERMS` and the bold terms of the volumes and the paper. `tests/test_thesis.py` enforces it.
- **Verify an adversarial finding against the general theory before writing it.** The same pass
  called «the antisymmetric part is a turn» false. It is the spin, a local rotation, as in continuum
  mechanics; what it doesn't promise is circling trajectories. The finding was right about the
  overclaim and wrong about the word.

- Each piece says which layer it is and where to go down for the proof. The popular layer
  simplifies the path, never the statement: no dropped hypothesis, no «exists» turned «for all», no
  measurement called a guarantee.
- **Labs belong to a layer** (`layer` in `analysis/nav_map.py`): check that each volume's running
  example can be run in a lab its page links (`VOLUME_LABS`), and that each lab cites only its own
  layer and the one below (`tests/test_layers.py`). The labs built so far are academic, so they cite
  the paper and never a volume. Introductory and divulgation labs are on the roadmap.
- The reading guide's series ↔ paper table is part of this layer: check it against every term
  that changes meaning across volumes.

## 6. The copy desk

Apply the voice rules of the 2026-10-30 review §4 and STYLE_GUIDE. Measure, don't eyeball:
mean sentence length (first draft 22.5 words), sentences over 40 words, cross-references per
paragraph (first draft 0.33), words to the thesis, symbols per 100 words. Extend
`tests/test_paper_readability.py` for an extract's numbers rather than writing a new checker
(memory: grep for an existing guard first). In Spanish: one register per piece (rioplatense
for the Siglo XXI line, neutral for Planeta and journals), no English calques, «por lo tanto»
for implication and «entonces» only for time.

## 6a. The voice desk (STYLE_GUIDE §XXIV)

The paper, every volume and the texts that present the work (README, reading guide,
`CITATION.cff`) speak in the third person, never the second or the first; they describe and do
not persuade; they use verbs and nouns and do not evaluate. The labs and the site's interface are
another use: they address the reader, and the second person is allowed there (author,
2026-10-30). Continuation-freedom is glossed «seguir siendo uno mismo», everywhere.
`tests/test_paper_voice.py` checks it; a new presenting text joins its list.

## 6b. The cadence desk: no wall of text

Apply STYLE_GUIDE §XXIII and measure it: no paragraph over 120 words (an abstract up to 160),
no more than four prose paragraphs before a break (heading, list, display, table, statement),
sentences around twenty words, each paragraph opening with its claim, each section closing on
what changed for the reader. `cadence()` in `tests/test_paper_readability.py` gives the numbers,
and every `manuscript/volumen-*.md` is held to them by `test_series_texts_keep_the_first_draft_cadence`.
Name new volumes `volumen-<n>-<slug>.md` so the guard sees them. Breaks are earned: bullets that
chop an argument are the same defect in another shape. The editorial report itself follows the
same rules.

## 6c. The edition desk (the HoTT book): what exactly is being refuted?

- One source: the `.md` files generate the site and the PDFs; nothing is edited in a build
  product. The PDF is built only on request (CLAUDE.md).
- Every printed or downloadable edition names its edition number and its git tag. An erratum that
  touches a statement goes to that edition's errata page and to `CHANGELOG.md`.
- The front door agrees with itself: title, number of volumes, «what is new» and dates are the
  same in README, `CITATION.cff`, the reading guide, the paper's abstract and the site.
- Decided 2026-11-06: text CC BY 4.0, code MIT (`LICENSE-CODE`); each edition is a tag `edicion-N` with a Zenodo DOI, opened by a change to a statement, hypothesis or mark (`ERRATA.md`). Check that a release has its tag, its DOI in `CITATION.cff` and its errata section.

## 7. The production rules this project already learned

- **Extract, never move.** `paper.md` stays the single source. A piece lives in `manuscript/`
  with its own numbering, a loss audit against `paper.md` (`analysis/loss_audit.py`), and
  citations to the others by registry id.
- **No edit to `paper.md`** without the user's sign-off in that turn (CLAUDE.md, «Conventions»). No PDF build and no
  publishing (`publish_web.py`, gh-pages) unless asked.
- **Translation last**, on a frozen piece, with `manuscript/GLOSSARY-en.md`.
- Run an independent newcomer read and a hostile-referee read of each finished piece in
  separate agents, handing them the piece's claims as hypotheses to refute.

## 7a. The academic layer is an article with companion monographs

The author, 2026-11-13: «every appendix is a companion monograph». The paper stays one source and one
numbering. It is read and shipped as six pieces, each with its own shelf: the article, three
monographs, readings and proposals, and the apparatus. The pieces are declared, with reader and
promise, in `analysis/monographs.py`, and reviewed in `reviews/division/editorial-monografias-2026-11-13.md`.

When judging a piece of the academic layer, use its own shelf, not the whole paper's. Before moving a
section between pieces, read the citation graph: the seam is where citations thin out. L split
cleanly that way, L.1–L.2 to the slow game and L.3–L.4 to the automata. A new appendix must join a piece,
or `tests/test_monographs.py` fails. Citations between monographs have ceilings that only go down.

## 7b. Running the committee: independent readers, then verification

A whole-project round runs as separate agents, none of which edits anything. Each states its
coverage, and the coordinator writes their findings into the repository. The roster of 2026-11-06:

1. the series read in order (sequence cost, self-containment, newcomer lens);
2. the alignment desk (§5b) for every volume;
3. the paper's body in order as a hostile referee, **plus the uncommitted diff** hunk by hunk;
4. the paper against `sources/`, the two verification tables, NUCLEO and MAPA;
5. the committee (§1–§2 for every house) and process consistency (skills, CLAUDE.md, front door);
6. the layer and edition desks (§5c, §6c).
7. the essence desk (§0): run `essence-finder` and `python3 analysis/essence_check.py`, and report
   each root at the door, in the series and in its home volume, with the weights of §10.

What that first round taught:
- **Verify every finding before it enters the report.** One reader reported an Apéndice O row as
  missing; the row existed under the file name.
- **Look for your own regressions first.** Five formulas broken by the same day's renames and a
  ⊢ placed on an unmechanized claim came from the coordinator's own edits.
- **A rename or retraction that stops at the paper is a finding.** The day's renames had not
  reached the supplementary table, `TEST_SUMMARY.md` or NUCLEO.
- **Hand each reader the previous round's report** so it checks what is still open instead of
  re-finding what is fixed.

## 8. Output: the editorial report

One file per piece and round in `reviews/division/` (named `editorial-<piece>-<date>.md`),
indexed in that folder's README. Sections:

1. **Shelf**: reader, house and line, promise, comps.
2. **Verdict** and the paragraph behind it.
3. **Structure letter**: what moves, what goes, what the piece must restate.
4. **Outsider desk** and **rigor desk** findings, each with its verification status against
   the live file.
4b. **Alignment** (§5b): the «En el paper» section per volume, or its gaps.
4c. **Layers and editions** (§5c, §6c).
5. **Line notes**: measured numbers before and after, and the worst ten sentences rewritten.
6. **Punch list**: highest priority first, written out in words (no bare priority codes), each
   item marked as needing the author's decision or not.

Then feed back: a failure seen twice becomes a STYLE_GUIDE rule or a guard, and this skill's
table gains the lesson.

<!-- Referencias a los volúmenes: las genera analysis/volume_refs.py desde el `id:` de cada manuscript/volumen-*.md; no editar a mano. -->
[v:46cbea25]: ../../../manuscript/volumen-8-reglas-que-sobreviven-al-calor.md "vol:46cbea25-a588-482f-a0d4-3013e5c1bd88"
[v:5e21a45c]: ../../../manuscript/volumen-2-seguir-siendo-uno-mismo.md "vol:5e21a45c-953d-4366-b592-3ab269b1ec3d"
[v:7c108629]: ../../../manuscript/volumen-3-identidad-y-cultura.md "vol:7c108629-60e3-4853-93d6-7c61ab4faedd"
[v:8b1b0f28]: ../../../manuscript/volumen-7-empujar-una-regla.md "vol:8b1b0f28-0d38-419a-ad40-24271dac97b1"
[v:90e04893]: ../../../manuscript/volumen-4-la-carrera-de-las-reglas.md "vol:90e04893-b645-40ee-9ce5-2c7215902e52"
[v:94a8b2bf]: ../../../manuscript/volumen-9-el-peso-de-la-clave-correcta.md "vol:94a8b2bf-80f7-40c4-8608-5332b817a790"
[v:dee69cb0]: ../../../manuscript/volumen-1-la-libertad-se-mide.md "vol:dee69cb0-b295-48ff-b3ad-7f90ab779f60"
[v:e4265d85]: ../../../manuscript/volumen-6-la-atencion-tiene-energia-libre.md "vol:e4265d85-4e17-4e2e-84b0-a7c0f9b881cb"
[v:ef502799]: ../../../manuscript/volumen-5-la-reina-roja-de-las-reglas.md "vol:ef502799-8b23-444f-9566-57348bad9485"
