# Linear-reading restructure — status and remaining plan (2026-07-31)

**Origin:** user asked "what's missing for a linear reading, where's it breaking and why —
move development to appendices, keep only conclusions in the body, unrelated data to
sources/." A full front-to-back Opus read (`Plan` agent) produced a 13-item punch list.
This file tracks execution status so a future session can pick up without re-deriving it.

**Full original punch list, for reference:** P1–P13, described in this session's
conversation history and re-summarized below with current status. Line numbers in the
"remaining" section are from the original audit pass and **will have drifted** — re-locate
each by grepping the anchor text quoted below before editing (STYLE_GUIDE §XIV: verify
against the live file, don't trust a prior pass's line numbers).

## Done (safe tier — prose trims + `sources/` relocations)

- **P9** — §5 item 10: second-derivative computation moved into Apéndice G.8's proof, body keeps the conclusion.
- **P10** — §3.2: Wald SPRT procedure detail moved to a new Apéndice I glossary entry.
- **P11** — §4.5.6: redundant Mazumdar paragraph restating Proposición 7(vi) compressed.
- **P12** — Resumen: bloated Apéndice L/M description trimmed to 2 sentences.
- **P8** — §5 item 6 (disonancia): trimmed; full argument already lived in `sources/disonancia-reglas.md`.
- **P4** — §5 item 8 (interpretability survey): trimmed to the open problem + J-lens mention (kept, needed for the homonym warning) + Prescripción.
- **P3** — §5 item 9 (SGA/Dieckmann-Law): trimmed; content was pure duplication of Apéndice H.1/H.3.
- **P13** — Apéndice H.12 (RSI/TTT/Weco) and H.13 (DPO) compressed to single-paragraph entries, matching the style of neighboring H.6/H.10/H.11 entries.

**Commits:** not yet committed as of this writing — sits in the working tree on top of
`0515e5e` (the design-system commit) and the two paper commits before it (`d32c870`,
`10a3d35`).

## STYLE_GUIDE §VIII violation — found and fixed this session

The first pass of P8/P4/P13 inserted **literal `sources/*.md` file-path citations** into
the body (e.g. `` (`sources/disonancia-reglas.md` desarrolla el argumento completo) ``) —
a direct violation of STYLE_GUIDE §VIII's first rule: *"Nunca citar, en el texto final, un
archivo que el lector del documento terminado no puede abrir... `sources/*.md`..."* The
user caught this by inspection. Fixed by removing all four citations (§5 items 6 and 8,
Apéndice H.12, H.13) and rewriting each passage to be self-contained — per §VIII's own
resolution rule: if the cited content is dispensable, delete the citation entirely rather
than leave the filename; don't just delete the parenthetical and leave a dangling
reference (this required re-writing the J-lens/Gurnee sentence in item 8, since a first
mechanical deletion left "Gurnee et al." and "espacio-J" referenced before being
introduced — re-verified with STYLE_GUIDE's own detector: `grep -n '\.md`\|`sources/\|`NUCLEO\|`analysis/\|`coq/'` now returns nothing).

**Lesson for the remaining items below:** any relocation to `sources/` must end with that
exact detector grep returning clean — do not trust "I removed the citation" without
re-reading the full sentence for orphaned terms (STYLE_GUIDE §XII's same discipline).

## All 13 items done (2026-07-31)

P2, P6, P7, P5, and P1 (below) are now complete, in addition to the safe tier above.
Verified after each: `awk '{ if (length($0) > 900) print NR }' manuscript/paper.md`
(clean), paren balance unchanged from its pre-existing +1 baseline, and the STYLE_GUIDE
§VIII detector clean. **P1 in particular** (§4.5.7/§4.5.7bis → Apéndice K) was done as a
**merge, not a renumber**: §4.5.7 and §4.5.7bis were folded into one short `#### 4.5.7`
body section (conclusion only) plus new `### K.2`/`### K.3` subsections in Apéndice K
(retitled "Detalles técnicos de §4.5", with the existing Hopf content becoming K.1). This
retired the `bis` suffix **without** renumbering §4.5.8–§4.5.11 or any statement number —
a lower-risk path than the literal "fold into K, shift everything" the original audit
described, verified by `grep -c "4\.5\.7bis"` returning 0 across `manuscript/paper.md`,
`NUCLEO.md`, and `sources/coq-verification-table.md` (both dev docs updated too, for
consistency, though they're outside STYLE_GUIDE's scope). All 13 inbound `4.5.7`/`4.5.7bis`
references were individually re-pointed to either `§4.5.7` (the merged summary) or
`Apéndice K.2`/`K.3` (the specific regime's full development), not batch-replaced.

**Not committed yet** — still sits in the working tree.

## Post-completion independent review found 8 real problems — all fixed and re-verified

Per STYLE_GUIDE §XIV ("una revisión limpia no es un documento limpio"), an independent
Opus review of the full diff against `sources/*.md` destinations found genuine information
loss the "done" claim above missed:

1. Apéndice C's Coq verification claim for the Gibbs/KL identity was deleted with no
   record left anywhere (not §6.4, not `sources/coq-verification-table.md`) — restored
   plus a proper table row added.
2. The merged `#### 4.5.7` self-contradicted (heading "condicionalmente", body
   "incondicionalmente") and dropped the real asymmetry (linearized kernel = unconditional
   theorem; damped wiring = conditional on $T$) — rewritten to state it explicitly, in two
   places (the section itself and the §4.5.5 preamble).
3. **P2's relocation never actually happened** — §6.1 items 6/7 were net-deleted, not
   moved to the Apéndice L/M preambles as claimed. Real conclusions were gone: Prop 10's
   "nunca los Hessianos congelados", Prop 11's "nunca desestabiliza sola", Prop 13's
   explicit refutation, Observación 9, Apéndice M's Corolario 5. Restored as self-contained
   glosses (STYLE_GUIDE §XIII's own prescribed fix — state what each result says, not just
   its number) with the statement numbers appended for navigability, not as a bare list.
4. §6.1 item 7's header ("dos hechos probados") didn't match its body (only one fact
   survived) — fixed by the same restoration.
5. Three references (Bricken 2023, Elhage 2021, Meng 2022) were orphaned — cited only in
   the bibliography after their one in-text mention got trimmed — re-cited in §5 item 8.
6. §4.5.10 downgraded "verificada en Coq... no mecanizada" to a bare "demostrable" and
   dropped the R≥3 counterexample's Coq attribution — both restored.
7. Two Apéndice K descriptions (§6.3's map, the "El paper termina acá" box) still called K
   "un detalle técnico puntual" after it grew to three subsections — rewritten.
8. §5 item 1(c) pointed at plain "Apéndice K" for Hopf — now "Apéndice K.1".

**A second independent pass re-verified all 8 fixes landed correctly** (not partial, no
new grammatical breaks, no reintroduced bare-number bloat, both invariants — megaparagraph
check and paren balance — still clean) and caught two cosmetic nits, both fixed: a verbless
sentence fragment in the §6.3 K bullet, and missing statement-number pointers in the
restored §6.1 items 6/7 (added back after the prose gloss, for navigability, without
regressing to the original bare-list violation).

**Lesson for next time:** when a fix claims "moved to X", verify the destination file
actually received the content — don't trust the fix's own description. This is now the
second time in this session a completion claim didn't hold up under independent review
(the first was the STYLE_GUIDE §VIII file-citation issue). Budget the second pass as
standard practice for any multi-item relocation, not just for high-risk items like the
Apéndice K fold.

### P2 — §6.1 items 6–7: 46-line précis of Apéndice L/M the body doesn't use
**Anchor text:** item 6 starts "**Apéndice L** (nuevo; construcción, elemental..."; item 7
starts "**Apéndice M** (nuevo; propuesta, no demostrada...".
**Verdict:** trim body to 2–3 sentences each; move the enumeration into the Apéndice L
preamble and Apéndice M preamble (their own sections, not a `sources/` file — no §VIII
risk here).
**Risk:** ⚠️ Proposiciones 14, 16, 17 are **⊢** in §6.4 — relocate their descriptions
byte-identically, don't re-summarize from memory (STYLE_GUIDE §XIV: manual re-translation
under time pressure is this project's one documented source of a real error). Don't
renumber §6.1's item slots — `§6.1, ítem 1` is cited elsewhere.

### P6 — §4.5 preamble: 20-line goal-metaphysics aside
**Anchor text:** the paragraph following the locomotion/espacio-vital opening of §4.5,
leaning on Apéndice H.9 and Definición 9 (Apéndice E) before either is introduced.
**Verdict:** trim body to the locomotion analogy + one sentence; move the "$\tilde C$ no
es una meta externa" argument to Apéndice H.9 (which already makes the same point at its
own guardrail paragraph — check for redundancy before pasting, may just need a stronger
pointer rather than a duplicate paragraph).
**Risk:** low-medium. Keep the honest gap-flag ("no es algo que este paper pruebe")
verbatim — relocate it, don't cut it (CLAUDE.md root-cause rule).

### P7 — §4.5.10: Coq-coverage narration + raw numeric witness in the body
**Anchor text:** the multiplicity paragraph with `C=(-1,0,1)`, `V=(-1,10,-1)` and inline
"0 admits" / Coq narration.
**Verdict:** relocate the derivation + numeric witness to Apéndice G (next to G.20/G.22);
body keeps the (H1)–(H4) table, Observación 5/6, and the conclusion sentence. Delete the
inline Coq coverage narration per STYLE_GUIDE §XII (Coq coverage has one home: §6.4).
**Risk:** ⚠️ Observación 5 and Observación 6 are both **⊢** in §6.4 — their statement boxes
must not be touched, only the surrounding prose narration.
**Lower-priority instances of the same pattern**, not yet located precisely: Apéndice C
(×4) and Apéndice G (×2) per the original audit — re-grep for inline Coq narration
(`0 admits`, `Admitted`, `compila sin`) before touching these.

### P5 — §4.5.8's forward dependence on Apéndice-L objects
**Anchor text:** `Por la Proposición 10(i)`, `(Corolario 3)`, `el árbol de decisión del
Corolario 4`, `$\widehat B_A:=\iota^{-1}(\widehat A)$` inside §4.5.8.
**Verdict:** apply STYLE_GUIDE §XIII's prescribed fix — a self-contained one-line gloss at
each use site (the fact the body actually needs, not the full statement), **not**
promotion of the appendix content into the body. Do NOT move §4.5.8 itself — it has 9
inbound references and is the body's "la libertad se mide" payoff.
**Risk:** medium. Touches statement wording of Observación 4 and Proposición 8 (neither is
in §6.4's ⊢/◐ list, so no Coq claim is weakened) — but Proposición 5 and Teorema 1 (◐) are
cited inside them; leave those citations byte-identical. `grep -c "Proposición 10"`
before/after.

### P1 — Fold §4.5.7 + §4.5.7bis into Apéndice K (the biggest, do last)
**Anchor text:** section headers `#### 4.5.7` and `#### 4.5.7bis`.
**Verdict:** relocate both wholesale into Apéndice K, retitled "Detalles técnicos de
§4.5" (K.1 Hopf — existing content, K.2 régimen linealizado, K.3 régimen amortiguado).
Body keeps the existing "Alcance del Teorema 1" summary box plus one pointer sentence in
§4.5.5. This retires the last surviving `bis` label.
**Risk:** ⚠️ HIGH. ~12 inbound cross-references to `4.5.7`/`4.5.7bis` must move together
(STYLE_GUIDE §XII: "un renombre/movimiento se propaga a todo el documento o no se hace").
Both subsections carry `*(Verificación mecánica: §6.4.)*` pointers that must survive
verbatim. Do not reword the (H1)/(H4)/`S_J≻0` status cells — they map to §6.4 rows. Budget
a dedicated `grep -c "4\.5\.7"` before/after pass, and per STYLE_GUIDE §XIV, a second
independent verification round given the reference count.

## Suggested execution order for the remainder

1. **P2** — prose-only relocation within existing appendices, no `sources/` risk.
2. **P6** — check Apéndice H.9 for redundancy before pasting; likely just needs a
   stronger pointer, not a full paste.
3. **P7** — migrate/verify Coq facts against §6.4 and `sources/coq-verification-table.md`
   *before* deleting any narration; never touch the Obs 5/Obs 6 statement boxes.
4. **P5** — the §4.5.8 self-contained glosses; medium risk, well-scoped.
5. **P1** — last, dedicated pass, before/after `grep -c` + a second verification round.

After each item: re-run the STYLE_GUIDE §VIII detector
(`grep -n '\.md`\|`sources/\|`NUCLEO\|`analysis/\|`coq/' manuscript/paper.md`) and the
megaparagraph check (`awk '{ if (length($0) > 900) print NR }' manuscript/paper.md`) —
both must return clean before considering an item done.
