# Editorial report: the whole project (2026-10-30)

Method: `.claude/skills/editorial-review/SKILL.md`, including the field-manual lens and the
cadence desk (STYLE_GUIDE §XXIII). Three independent readers: a newcomer with secondary-school
math, a hostile referee who also plays the critic of Wolfram's *A New Kind of Science*, and an
acquisitions editor reading the whole list. I checked every load-bearing claim against the live
files. **[V]** marks a claim I verified; **[J]** marks editorial judgement. Nothing was edited
outside this report, the cadence detector and its guard.

## 1. The verdict, in one paragraph

The project has one surface ready to sign, one plan worth signing, and no volume yet. The reading
guide passes every test: short, plain, with paths and an action at the end. The series plan passes
the Incerto test on paper. Everything else is a monograph, a notebook or a build manual, and
each sends a newcomer away before the hook pays off. The fix is not more text. It is one front
door, one pitch, one volume written, and the bridge between the two halves of the title stated as
what it is: a shared read b(T), not shared dynamics.

## 2. Shelf and verdict per surface

| Surface | Reader | Verdict | Most damaging problem |
|---|---|---|---|
| `manuscript/GUIA_DE_LECTURA.md` | about to open the paper | **sign** | glosses continuation as «cambiarse sin disolverse»; the paper says «seguir siendo uno mismo» |
| series plan, `reviews/division/` | the author | **sign** | no volume exists; no field-manual volume in it |
| `manuscript/paper.md` | a specialist (Springer monograph) | **revise, as monograph only** | Apéndice K (37.6k words) is twice the body; §1.1 and §7 end on what is open |
| `README.md` | a GitHub visitor | **revise** | never links the deployed site; the first action is installing a toolchain |
| the 11 labs | learns by running things (O'Reilly) | **revise** | the automaton lab, stop for the title's second half, never mentions attention or temperature |
| Coq bundle (browser) | a skeptical referee | **revise** | 32 curated files of 239; none of the core files |
| `CITATION.cff` | someone citing | **revise** | nothing stable to cite: no DOI, version `HEAD` |
| `MAPA_CONCEPTUAL.md` | the graph's reader | **revise** | Teorema 1 is ✓ on the map and ◐ in §1.1, and the graph shows no legend |
| `NUCLEO.md` | the author and agents | **decline as public** | a 30.9k-word lab notebook; mark it internal |

## 3. The findings that matter most

**The bridge sentence survived the correction [V].** Apéndice F now says the residual and
replacement updates are two wirings of one read b(T), with fixed points b = p and b = 0. But
§2.3 still says the reduction «es lo que hace que las dos libertades del cuerpo se apliquen al
autómata sin traducción intermedia» (paper.md:396–397). The two freedoms are defined on the
residual update, so that sentence claims the dynamics transfer. This afternoon's sweep grepped the
old wording and missed the paraphrase. The class is "a sentence that joins the two halves of the
title", and it needs a search by meaning.

**Three claims in the front say more than their statements [V].**
- «es exactamente la computación de atención a temperatura cero» (paper.md:26–27). Proposición 1
  is a limit T → 0⁺, not an equality at any temperature (paper.md:383–386).
- Corolario 6 is titled «las reglas separables por coordenada fallan necesariamente»
  (paper.md:177 and 7031). It needs g unbalanced and non-constant: s_i·s_j is separable and
  survives every T by Proposición 21(ii). Apéndice O already states it correctly.
- The §1.1 row for Proposición 24 drops «one player, given regions, value through the key».

**Prior art is under-credited where a referee will look first [V].**
- Yang, Strobl, Chiang and Angluin, arXiv:2412.09925 (temperature takes soft attention to hard
  attention), is cited nowhere. It bears on Proposición 1 and Proposición 16.
- Geshkovski et al., arXiv:2312.10794, is missing; their NeurIPS paper is cited.
- Ramsauer et al., arXiv:2008.02217, is cited elsewhere but not at Proposición 24, whose
  closest-precedent paragraph names only Geshkovski (paper.md:5262–5268). The log-partition as
  the energy of attention is theirs. The novelty is the converse and the slow copy.

**The browser bundle hides the credential [V].** `analysis/build_coq_web.py` curates 32 files.
`FreeEnergyRecursionConverges.v`, `Proposicion24Closed.v`, `EmpujarUnaRegla.v`,
`FourierWalshGeneralN.v` and `Observacion16ClosedForm.v` are not among them. Its docstring still
says 177 files. The landing page is titled after `SlowRuleGameLQ.v`.

**The site exists and nobody is told [V].** CI deploys to
`https://ciegovolador.github.io/libertad/` on every push to `main`. The README never links it, and
instead tells a non-programmer to install uv, node, pandoc and typst.

## 4. Outsider desk

The register a referee will quote as a manifesto [V]:
- paper.md:64–71: «una red *es* una matriz… $p$ es el objeto de la psicología computacional y $E$
  el de la sociología computacional… un lenguaje común para la vieja tensión agencia ↔ estructura».
- paper.md:1625–1627: «la pregunta con la que el marco pasa de explicar la libertad a explicar
  reglas».
- paper.md:35: «Qué es nuevo: la definición operativa que conecta las piezas de punta a punta».
  The pieces share a read, not an instance.

These belong in the book, as readings. The papers say «Modelamos…» once and claim their own result.

The measurement layer is honest but thin as a contribution [J]: Observación 1 calls itself an
unpacking of definitions, Observación 2 is one-line non-identifiability, Proposición 2 is the
mean-value theorem. All are ⊢; mechanization does not make them the headline. The real delta is
the noise-operator dictionary with the quantitative threshold at general n, and now the exact
one-bit probe of `EmpujarUnaRegla.v`.

## 5. Cadence desk

Measured with `cadence()` after fixing three detector artifacts, each found by reading the longest
run by hand: result anchors hid headings, code counted as prose, glossary entries counted as a wall.

| Surface | Words | Walls | Sentences > 40 | Mean sentence | Longest run |
|---|---|---|---|---|---|
| first draft (target) | 2,006 | 1 (abstract) | 3 | 19.2 | 3 |
| paper body, §1–§7 | ~19k | 25 | 78 | 31.2 | 6 |
| Apéndice K | 37,582 | 68 | 233 | 38.5 | 7 |
| Apéndices H, J, L | 12k | 17 | 56 | 42+ | 7 |
| README | 2,203 | 1 | 6 | 28.7 | 3 |
| reading guide | 908 | 0 | 2 | 24.0 | 2 |
| NUCLEO | 30,936 | 10 | 31 | 27.3 | 7 |

The worst prose is in the appendices, where the mean sentence passes 40 words. The body's ceiling
is now a guard and only goes down.

**The field-manual test fails at almost every exit.** §1.1 ends on «Lo que queda abierto»
(paper.md:182–183), the abstract and `CITATION.cff` on «la clasificación general sigue abierta»,
§7 on «sigue abierto», `coq/README.md` on «Andamiaje sin mantenimiento». The surfaces that pass are
the reading guide («Leer el cuerpo de corrido…») and the campo lab, whose ending is the best in the
project: «Esto es lo que sentís cuando algo te llama la atención sin que lo decidas».

**One pitch, four drifting copies.** The three-sentence pitch lives in the README, the reading
guide, the abstract and `CITATION.cff`, and the last drops attention altogether. Keep one, derive
the rest.

## 6. Readers with no surface

- **The practitioner.** A field manual, «cómo medir la libertad de un sistema que operás», is in
  the skill's table and nowhere in the series. Its chapters exist: Observación 2, Proposición 2,
  the meta lab, and the exact one-bit probe.
- **The general Spanish reader.** The book is unwritten.
- **The machine-learning theorist.** Proposición 24 lives only inside Apéndice K.13.
- **The teacher.** Nothing.

## 7. Punch list

Highest priority first. Items marked **(decisión del autor)** need you; the rest are mine to do.

1. **(decisión del autor)** Fix the bridge sentence at paper.md:396–397 to «la misma lectura
   b(T), con otro cableado», and add the class to `tests/test_corrected_claims_stay_corrected.py`
   so a paraphrase cannot return. It edits `paper.md`.
2. **(decisión del autor)** Scope the three front claims: «en el límite de temperatura cero»
   instead of «exactamente»; Corolario 6's title and §1.1 row with «con g no balanceada ni
   constante»; Proposición 24's row with its hypotheses.
3. **(decisión del autor)** Add the three missing citations with their stated delta, after
   checking each identifier again: Yang et al. at Proposición 1 and 16, Geshkovski 2023 at §6.2,
   Ramsauer at Proposición 24.
4. Add the core files to the browser bundle, label the picker by result, retitle the landing
   page, fix the stale count.
5. **(decisión del autor, it is publishing)** Link the deployed site from the README's first lines,
   or say plainly that it is built locally.
6. Write volume 1, `manuscript/volumen-1-empujar-una-regla.md`, prior art first, in the
   first-draft cadence (the guard checks it).
7. **(decisión del autor)** Add a field-manual volume to the series and place it in the order.
8. **(decisión del autor)** One pitch for the four front doors; settle «seguir siendo uno mismo» and
   vos or uno.
9. Rebuild the automaton lab around Proposición 1 and temperature, with the unvalidated metrics
   below it.
10. **(decisión del autor)** Close §1.1, §7 and the abstract on what the reader can now measure,
    with the open items gathered in «Alcance».
11. Mark `NUCLEO.md` internal; give the MAPA graph a legend for its marks.
12. **(decisión del autor)** `CITATION.cff`: a version and a DOI (a Zenodo release) when you choose
    to publish.

The lesson fed back: a correction that joins two parts of the theory must be swept by meaning,
not by its old wording (added to `retraction-sweep`).

## 8. Status the same day, after the fixes

Each item was checked against Definiciones 1–2 before it was edited.

- **Done in `paper.md`:** the bridge sentence of §2.3 (now «pasa la lectura b(T)… las dos
  libertades no pasan solas»), «exactamente» in the abstract (now the zero-temperature limit, with
  the state replaced), Corolario 6's title and §1.1 row (with g unbalanced and non-constant),
  Proposición 24's row (with its hypotheses), «Qué es nuevo» (three results, as a list), the
  credits to Yang et al. 2024, Geshkovski et al. 2023b and Ramsauer et al. at Proposición 24, and
  every first-person question moved to the third person.
- **Voice, by the author's rule:** third person and description in the paper, README, reading
  guide and `CITATION.cff`; the labs keep the second person, a different use. Seventeen evaluative
  words removed from the paper. STYLE_GUIDE §XXIV and `tests/test_paper_voice.py` hold it.
- **Dissolved:** the README link to the deployed site. The Pages address redirects to a custom
  domain that answers 404, so the site is not live, and publishing is out of scope.
- **Dropped by the author:** the field-manual volume. Its format and essence stay: short volumes,
  each section closing on what changed for the reader.
- **Done:** the browser bundle carries the five headline files, chips named by result, the
  landing page titled by the work; `NUCLEO.md` marked internal; the map says that ✓ and ⊢ are two
  axes; the automaton lab states the bridge to attention and links the soft-automata lab.
- **Written:** volume 1, `manuscript/volumen-1-empujar-una-regla.md`, 1,452 words, every claim tied
  to a theorem; it passes the cadence and voice guards.
- **Still the author's:** a version and a DOI for `CITATION.cff` when publishing is chosen.
