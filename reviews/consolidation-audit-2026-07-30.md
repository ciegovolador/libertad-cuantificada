# Consolidation audit — `manuscript/paper.md` (SOLID / DRY / KISS / YAGNI)

**Date:** 2026-07-30 · **Author:** Claude Code (opus, read-only) · **Method:** full
front-to-back read of the current `manuscript/paper.md` (3532 lines) plus `STYLE_GUIDE.md`
(read first, per its own §IX/§X/§XI codification of exactly these concerns). No file except
this one was written. This is an analysis producing a plan, **not** an implementation:
nothing in `paper.md`, `NUCLEO.md`, or `sources/` was touched.

All line numbers are the **current** file. Every finding cites an exact location so the user
can verify it directly. Findings that would touch a Coq-verified claim's wording, a
cross-reference, or an already-settled STYLE_GUIDE decision are flagged under **Risk**.

---

## Top-level verdict

**No — the paper does not yet read as "one linear flow" front-to-back through §1→§7, but it
is close, and the break is localized.** §1 through §4.4 read cleanly and linearly: each
`##`/`###` section opens with its Capa-1 "Ancla intuitiva," introduces one object, and points
forward correctly. The flow breaks at **§4.5** (the 11-subsection core, incl. a §4.5.7bis) and
does not fully recover until §6. The body is admirably disciplined about *not* smuggling
exploratory content into §1–§7 (the YAGNI risk the task flagged is largely absent — Apéndice H
is honestly quarantined), so this is a *consolidation* problem, not a *cut* problem.

**Single biggest structural obstacle: the global-counter numbering scheme, and the
insert-where-convenient discipline it forces.** The paper numbers statements "por contador
global … no por orden de aparición" (§4.5 preamble, **L565–567**) and has to *apologize for it
in the text itself*. That footnote is the tell: the scheme is an **OCP violation** (open for
extension only by breaking sequence or appending a `bis`/`ter` suffix — never by clean
insertion). Its symptoms are everywhere and they are the mechanical root of the §4.5 flow break:

- **Out-of-order statements:** Proposición **18** is stated at **L826** (§4.5.5), *before*
  Proposición **8** at **L851**; Proposiciones **9–16** live in Apéndices L/M yet are numbered
  *below* body-resident Prop **17** (**L1027**) and Prop **18**; Observaciones appear in the
  order 1, 1bis, 1ter, 2, 3, **7, 9, 10** (body), then **6, 8** (Ap. L), then **4, 5** (Ap. M).
- **`bis`/`ter`/`bis`-again suffixes:** `1bis`, `1ter` (Ap. C, L1635/1647), `3bis` (Obs 3),
  `7bis` (§4.5.7bis), and in the proof appendix **G.3bis sits between G.4 and G.5** (L2104).
- Because statements were inserted where convenient rather than renumbered, the *same insert
  habit* produced the forward-reference break below (Finding **S1**): the body consumes
  proof objects (Proposición 12) that were appended to Apéndice L.

Runner-up obstacle (biggest *reading-order* break for a first-time linear reader, as opposed
to biggest *extensibility* failure): **§4.5.8's dependence on Apéndice-L machinery** —
see Finding **S1**.

Category counts: **DRY 6 · KISS 4 · YAGNI 3 · SOLID 4 · linear-flow 3** (15 concrete findings;
some are cross-listed where a fix serves two principles, and the lead item is counted once).

---

## Prioritized punch list (most valuable simplification first)

### D1 — [DRY] Two canonical symbol tables: Apéndice A and Apéndice J are near-duplicates
- **Location:** Apéndice A "Símbolos y equivalencias" **L1482–1521** (30 table rows) and
  Apéndice J "Tabla de notación canónica" **L2761–2790** (28 table rows).
- **Principle / why:** Direct violation of STYLE_GUIDE §IX ("un símbolo, una nota, un lugar")
  and A's own opening claim "Esta tabla es el diccionario del paper … Un símbolo, un
  significado." Both tables cover the same symbol set (`p,E,e_i`; `N`; `C`; `V`; `S`; `α`; `T`;
  `b`; `H`; `⟨s⟩`; `λ',μ'`; `s,u,v`; `γ`; `𝓛`; `λ,ρ(J)`; `Λ`; `θ_X`; `J=S_J+A`;
  `α_fast,β_fast`; `ω_cycle`; `N∧C_i`; `κ`) with the *same* collision notes duplicated (e.g.
  the `H` entropy-vs-Hessiano note appears at **L1502** and again at **L2776**; the `λ'`-is-not-
  spectral note at **L1504** and **L2778**). The §6.3 reading map justifies J's separate
  existence ("resume el cuerpo entero, no sólo lo ya leído hasta A," **L1448–1450**), but that
  rationale is thin — it argues for J's *position*, not for a *second* dictionary.
- **Fix:** Merge into one table. Keep Apéndice A as the single symbol dictionary (it is
  referenced by name from the body — e.g. the §4.5 "Aviso notacional global," **L569** — as
  "el diccionario completo"). Fold any J-only rows (`Γ` covariance-cultura candidate, **L2770**;
  the extra `≠`-collision annotations) into A, then delete Apéndice J and its §6.3 map entry
  (**L1448–1450**). Renumber K/L/M references to the map accordingly.
- **Risk:** Medium. J is pointed at from §6.3 only; A is pointed at from many inline
  "ver Apéndice A" notes (**L569, L756, L775, L2746, L3221, L2839, L2900**) — those all keep
  pointing to A, so no inline pointer breaks. No Coq claim references J. The only settled-decision
  friction: §6.3 deliberately placed J late; merging overrides that placement, so confirm with
  the user (it is a reading-map decision, not a proof decision).

### D2 — [DRY] Teorema 1's scope + open-problem accounting is stated four times
- **Location:** "Alcance del Teorema 1" box **L571–578**; §4.5.9 "Qué prueba esta sección, y qué
  no" **L1049–1074** (incl. a second "Alcance condicional" box **L1071**); §4.5.10 table +
  Conclusión **L1076–1122**; §4.5.11 "Fronteras del teorema" **L1124–1138**; then §5 item 1
  **L1167–1185** re-lists (a) pasos constantes, (b) (H1)–(H4) softmax, (c) dinámica global — the
  *same three* open sub-items.
- **Principle / why:** DRY + STYLE_GUIDE §IX ("una posición se justifica una vez"). A reader
  crossing §4.5.9→§4.5.10→§4.5.11→§5 meets the "what's proved / what's open / (H1) is false in
  closed form" ledger four times. This is the single largest redundancy mass in the body and the
  main reason §4.5 feels heavier than the (clean, 12-line) Teorema 1 it exists to deliver.
- **Fix:** Designate §5 as the single home of the open-problem list (it already is, by title).
  Collapse §4.5.9 + §4.5.11 into one short "scope of Teorema 1" paragraph that states the
  conditionality once and points to §5 for the itemized open list; keep §4.5.10 (it carries the
  *substantive* Observación 9/10 results, not just accounting). Remove the duplicate "Alcance
  condicional" box at **L1071** (the **L571** box already says it).
- **Risk:** Low-medium. Touches no proof and no Coq claim (Obs 9/10 stay put). Must preserve the
  honest gap-flags per CLAUDE.md — the fix *relocates* them to one place, does not cut them.
  Verify no inline "(§4.5.9)"/"(§4.5.11)" pointer is orphaned (currently §4.5.11 is cited from
  §5 item 1 and §4.5.9 from the L1071 box).

### D3 — [DRY] The thesis phrase "no se siente; se mide" recurs 8× (some near-verbatim)
- **Location:** **L275** (§3.2 heading), **L1009** (§4.5.8 heading), **L1292**, **L1331**,
  **L1419** (§6.3), **L2047–2049** (F.5), **L2540** (H.9). Plus the "principio de medición por
  perturbación … un piso más arriba/abajo" motif at **L283–287, L1021–1024, L1607, L2039**.
- **Principle / why:** This is the paper's central slogan, so *some* repetition is intentional
  Capa-0/Capa-1 layering, **not** a pure DRY violation — flag with restraint. But the
  §6.3 (**L1419**) and F.5 (**L2047–2049**) instances are near-verbatim restatements of the
  §4.5.8 heading, and add nothing a pointer wouldn't.
- **Fix:** Keep the two *load-bearing* statements (§3.2 heading L275, §4.5.8 heading L1009).
  Demote the F.5 and §6.3 echoes to a bare cross-reference ("como en §4.5.8"). Leave the
  "un piso más arriba/abajo" motif — it is genuinely doing scale-linking work each time.
- **Risk:** Very low. Prose only, no cross-reference or proof touched.

### D4 — [DRY] "(H1) is false in the closed-form case" stated across 5+ sites
- **Location:** abstract **L24**; L571-box **L577**; **L645** (umbral rápido-lento para);
  Obs 9 **L1087–1094**; §4.5.10 Conclusión **L1122**; §5 item 1b **L1172**.
- **Principle / why:** DRY. The (H1)-falsa-en-forma-cerrada fact is epistemically load-bearing
  (do **not** cut it — CLAUDE.md), but it is *asserted* in five places when it is *proved* in
  exactly one (Obs 9 / G.17, verified in Coq).
- **Fix:** State it once as a result (Obs 9), once in the abstract, once in §5's open list; the
  L645 and L1122 restatements become "(H1) es falsa ahí, Observación 9." Do not touch Obs 9 or
  its Coq status.
- **Risk:** Medium — this claim is Coq-verified (Obs 9, G.17, 0 admits). Any rewording must not
  weaken it. Safest edit is deletion of the *restatements*, leaving Obs 9's wording byte-identical.

### D5 — [DRY] Cautela-marker density exceeds the project's own §IX threshold
- **Location:** whole document; ~92 markers (`≠`/`\neq`/`Nota:`/`no confundir`/`no es un[a]`/
  `homónimo`) in 3532 lines ≈ **2.6 per 100 lines**, above STYLE_GUIDE §IX's "más de ~2 cada
  100 líneas es sospechoso." Hotspots: Apéndice A/J tables (overlaps D1) and the §2.1 bold
  disambiguation (see K1).
- **Principle / why:** §IX "Sprawl de Cautelas" verbatim. The concept **does** appear in the
  style guide (§IX title: "Contra el Sprawl de Cautelas") and current instances exceed its own
  detector's bound.
- **Fix:** Fixing D1 (one symbol table) removes the largest cluster automatically. After that,
  audit remaining `≠`/`Nota:` in the *body* (not the table) against "does Apéndice A already
  cover this pair?" — if yes, delete the inline note.
- **Risk:** Low, once D1 lands. Do not remove collision notes that appear *only* in a table
  (those are the correct single home).

### K1 — [KISS] The §2.1 bold S/C disambiguation interrupts the flow with a caveat
- **Location:** **L186** — a bold, ~6-line inline block "(a) aquí … (b) en §4 y Apéndice C …"
  interrupting §2.1 immediately after Definición 2.
- **Principle / why:** STYLE_GUIDE §IX ("La demostración no es el lugar del descargo";
  "un símbolo, una nota, un lugar") — this is a symbol-collision note (`S/C` conducta vs `S/C`
  percepción/acción) inlined in the definitional flow, and the §4 route table (**L343–346**)
  plus Apéndice C already carry the (a)/(b) distinction.
- **Fix:** Compress **L186** to one sentence with a pointer ("La misma notación `S/C` reaparece
  con otra lectura en §4/Apéndice C; ver Apéndice A"), and let the §4 table be the single home
  of the percepción/acción split.
- **Risk:** Low-medium. Verify Apéndice A has (or gains) an `S/C`-two-readings row so the pointer
  resolves (currently the `S` row L1502-area covers `S` but the *two-readings* note lives inline
  at L186). This is the D1/D5 "give it one home" pattern.

### K2 — [KISS] §4.5 carries three parallel "routes to (H1)" plus a meta-paragraph about them
- **Location:** §4.5.6 (LQ), §4.5.7 (linear-attention), §4.5.7bis (damped/softmax), introduced
  by the meta-paragraph **L833–839** ("Las tres subsecciones que siguen … son rutas
  independientes …").
- **Principle / why:** KISS + SRP. Three independent closure routes is genuinely more than the
  narrative needs to *state the theorem*; §4.5.7 and §4.5.7bis are each a full table + prose
  block, and the reader must hold "which brecha does this one close" across both. This is real
  content (not cuttable), but its *presentation* is heavier than one linear pass wants.
- **Fix:** Do **not** cut any route (each closes (H1) for a distinct instance — load-bearing).
  Consider a single small comparison table (route | what it relaxes | what it buys | Coq status)
  replacing the two near-parallel prose tables at **L957–968** and **L989–998**, with the
  meta-paragraph L833-839 as its caption. Lighter, same content.
- **Risk:** Medium. §4.5.7/§4.5.7bis both carry "(Verificación mecánica: §6.4)" pointers
  (**L983, L1007**) and their claims map to Coq rows — a merged table must preserve each row's
  verification status exactly.

### K3 — [KISS] Corolario 5's bound is explained, then hedged, then re-hedged
- **Location:** **L936–950** — Corolario 5 states `ω²(1−sgn·ρ²)=2`, then adds "una cota que
  diverge sólo es *consistente con* … no la prueba por sí sola," then a "Calibre:" sentence
  re-explaining that the Prop-12(ii) bound "captura la divergencia pero no es ajustada."
- **Principle / why:** KISS / cautela-sprawl. Two consecutive hedges about the same
  bound-is-not-tight point.
- **Fix:** State the not-tight caveat once.
- **Risk:** Low. Prose only. (But see S1 — Corolario 5 also *forward-references* Prop 12, which
  is the deeper problem.)

### S1 — [SOLID/linear-flow] The body forward-depends on Apéndice-L proof objects (Proposición 12)
- **Location:** Proposición 12 is *stated and proved only* at **L2895** (Apéndice L), yet the
  body consumes it at **L943** (Corolario 5 bound), **L1013 / L1018 / L1033** (Observación 7,
  §4.5.8, "Por la Proposición 12(i)"), and **L1034** (Corolario 2, also Ap. L). Similarly
  Prop 7's L794-795 leans on "Lema 3, Corolario 2 (Apéndice L)."
- **Principle / why:** SOLID Dependency-Inversion / "one linear flow": the task explicitly names
  this failure ("the body silently assuming appendix-only machinery the reader hasn't seen yet").
  A front-to-back reader hits "Por la Proposición 12(i): **A … es no identificable**" in §4.5.8
  with no definition of Proposición 12 until 1900 lines later. §6.3 declares the dependency
  direction is body→appendix *forward pointers*, but here the body *uses the result*, not just
  points at it. This is the deepest cause of the §4.5 flow break and shares a root with the
  numbering scheme (Prop 12 was appended to L, so the body could only reference-forward).
- **Fix:** Two clean options. (a) Promote the *statement* of Proposición 12(i) (the
  "A = ½(Σ−Σᵀ), H no aporta antisimetría" fact that §4.5.8 actually consumes) into §4.5.5 next to
  Proposición 7, leaving its *proof* in Apéndice L per the body-affirms/appendix-proves
  convention — this is exactly the §III/§IV split the STYLE_GUIDE already endorses. (b) If
  promotion is too invasive, replace the body's "Por la Proposición 12(i)" with a
  self-contained one-line statement of the fact plus "(demostrada en Apéndice L, Prop. 12)."
  Option (a) is the root-cause fix (CLAUDE.md: prefer fixing the cause).
- **Risk:** Medium-high — touches proof-object cross-references. Proposición 12 and its LQ
  verification are Coq-adjacent (Prop 7/8 are ◐ in §6.4). Any promotion must keep the L2895
  proof and every "Proposición 12" pointer (10 sites, incl. L1502 table note, L2244, L2360,
  L3341) consistent — this is precisely the STYLE_GUIDE §XII "un renombre/movimiento se propaga
  a todo el documento o no se hace" hazard. Do a full `grep -c "Proposición 12"` before/after.

### S2 — [SOLID] Proved lemmas sit inside "Apéndice H — propuesta, no desarrollada"
- **Location:** Apéndice H is titled "(propuesta, no desarrollada)" (**L2305**), yet contains
  **fully proved** results: Lema H.9' (**L2477**, with `∎`), the embedding-weighted edit-metric
  Lema (**L2563**, `∎` via Wagner–Fischer), and the codimensión-de-generación Lema (**L2598**,
  proof sketch inline).
- **Principle / why:** SRP / honest labeling. A section declaring itself non-load-bearing that
  nonetheless proves three lemmas mixes "this is speculative" with "this is proven" — the exact
  SRP smell the task asks about. It is *not* a YAGNI violation (nothing in §1–§7 depends on
  them), but the container's title misdescribes its contents.
- **Fix:** Either (a) relabel the proved sub-items' status inline ("**Lema (demostrado)**,
  aunque el puente que motiva sigue siendo propuesta"), which H.9' already does partially, or
  (b) move the three proved lemmas to Apéndice L (which is the home for proved bivector/metric
  machinery) and leave H.9/H.10 as pure pointers. (a) is lower-risk.
- **Risk:** Low for (a); medium for (b) (cross-refs from F.4/§5 item 2/3 to "H.9"/"H.10" would
  need updating — **L1187, L1189, L553**).

### S3 — [SOLID/OCP] The numbering scheme itself (the top-level obstacle, actionable form)
- **Location:** apology footnote **L565–567**; out-of-order Prop 18@L826 / Prop 8@L851; Props
  9–16 in Ap. L/M numbered below body Props 17–18; G.3bis@L2104; Obs 1bis/1ter/3bis/6/8/4/5.
- **Principle / why:** OCP — "abierto a la extensión, cerrado a la modificación." The current
  scheme is closed to *clean* extension: every past insertion forced a suffix or a sequence
  break, and the paper had to *document its own numbering debt* in-text (L565), which itself
  violates STYLE_GUIDE §VIII (no narrating the editing process to the reader).
- **Fix:** Renumber statements **in order of appearance**, per-type (Definición 1..n,
  Proposición 1..n, Observación 1..n, Lema 1..n, Corolario 1..n), so the counter is monotone
  front-to-back and future inserts append at the end of a type or slot cleanly. Delete the L565
  apology footnote once order is monotone (it has no reader-facing purpose then — §VIII). Retire
  all `bis`/`ter`/`3bis` suffixes into the linear sequence.
- **Risk:** **High — this is the most invasive fix in the audit and the one most likely to
  desync cross-references.** Every statement is cited by number dozens of times across body,
  Apéndice G (proof headers keyed to numbers), and §6.4's Coq coverage table (which lists
  "Definiciones 1–4, Obs. 1–1ter, Props. 2, 3(iii–iv), 9–11, 18, Lema 1, Obs. 9, 10" by number,
  **L1463–1465**). A renumber must propagate to (i) every inline "(Proposición N)", (ii) every
  "*(Demostración: Apéndice G.n.)*" pointer and matching G-header, (iii) §6.1's by-number
  contribution list, (iv) §6.4's Coq table, (v) `sources/coq-verification-table.md` and the Coq
  `.v` theory names/comments if they reference statement numbers. **Recommend doing S3 last, as a
  dedicated pass with a before/after number-map, not folded into any other edit** — and only
  after the user confirms, since it is a large mechanical change with real desync risk (exactly
  the STYLE_GUIDE §XII failure mode).

### Y1 — [YAGNI, mild] "Empoderamiento" (𝔈) is developed across three appendices for a "propuesta de lectura, no un resultado"
- **Location:** Apéndice D Nota **L1714–1736**; Apéndice H.8 second half **L2422–2434**;
  Apéndice L.3 Observación 8 **L3177–3218** (incl. the 4-case (H(w),d) vitality table).
- **Principle / why:** YAGNI-adjacent. 𝔈 is explicitly "una propuesta de lectura, no un
  resultado" (**L1732**) yet accumulates a definition (D), an identity with combinatorial
  complexity (H.8), and a full Observación + table (L.3). All three are honestly labeled and all
  are in appendices (so **not** a body YAGNI violation), but the same non-result is elaborated in
  three separated places.
- **Fix:** Consolidate the 𝔈 material into **one** appendix location (D is its natural home) with
  L.3's Observación 8 and H.8's second half pointing to it, rather than re-deriving. Do not cut —
  it is honestly scoped.
- **Risk:** Low. Appendix-internal; no body claim depends on 𝔈.

### Y2 — [YAGNI, mild] §6.1 gives a not-demonstrated proposal (Apéndice M) a full numbered contribution slot
- **Location:** §6.1 item 7 **L1334–1347** — a paragraph-length contribution entry for Apéndice
  M, which is "propuesta, no demostrada" and, per the same item, "**primera mención**."
- **Principle / why:** YAGNI / weight-not-earned. Listing M as a top-line "Contribución" with the
  same visual weight as Teorema 1 slightly over-promotes a proposed-not-proved layer. Item 6
  (Apéndice L) has the same "primera mención" framing but L *is* proved, so it earns its slot.
- **Fix:** Keep item 7 but tighten it to its two *proved* facts (Prop 11 Lagrange identity,
  Cor 3 vanishing) plus one sentence that the identification with `B_A` is refuted (Obs 5), and
  move the speculative reading-candidates to a pointer. This aligns the slot's weight with what's
  proved.
- **Risk:** Low. Prose only; Prop 10/11 are ⊢ in §6.4 so keep their numbers/wording intact.

### Y3 — [YAGNI/labeling] "primera mención en el texto" phrasing narrates the document's construction
- **Location:** **L1301–1302** ("**primera mención en el texto** … no un resumen — el cuerpo no
  lo usa") and **L1335** ("**primera mención**, igual que el ítem anterior").
- **Principle / why:** STYLE_GUIDE §VIII ("Sin narrar el proceso de edición" / "Sin comparar con
  un borrador fantasma"): "primera mención en el texto" tells the reader about the *ordering of
  the writing*, not about the mathematics. A first-time reader has no fantasma to compare against.
- **Fix:** Replace with a content statement: "Apéndice L (construcción autocontenida; el cuerpo
  no la usa)." Drops the meta-narration, keeps the honest "not load-bearing" signal.
- **Risk:** Very low. Prose only.

### F1 — [linear-flow] §2.1 forward-references Apéndice H.15 (a "propuesta" appendix) for a substantive claim
- **Location:** **L191** — "salvo un mecanismo de trasfondo, Apéndice H.15 — permanece fijo" —
  the §2.1 claim that the value repertoire is fixed leans on H.15, which lives in the
  explicitly-non-developed Apéndice H (**L2649**).
- **Principle / why:** linear-flow + DIP. A load-bearing modelling assumption in §2.1 (the
  repertoire is fixed) is qualified by pointing 2400 lines forward into a "propuesta, no
  desarrollada" appendix. The reader can't resolve it in place, and the resolver is declared
  non-load-bearing.
- **Fix:** State the fixed-repertoire assumption self-containedly in §2.1 (it *is* used by Obs
  1ter and Obs 3, which are proved), and cite H.15 only as "el único canal que la rompe, tratado
  como trasfondo (Apéndice H.15)" — which is roughly what Obs 1ter L1662 already does. Ensure
  §2.1's version is standalone.
- **Risk:** Low-medium. Obs 1ter (G.1ter) and Obs 3 (G.3bis) depend on the fixed-repertoire fact
  and are Coq-adjacent; keep their wording. Verify the H.15 pointer still resolves.

---

## What NOT to change (guardrails observed)

- **The honest gap-flags stay.** Obs 9 ((H1) false in closed form), the "Falta para ser
  resultado" items (10 of them across Ap. H), §5's open-problem list, and the ◐/∅ Coq statuses
  are epistemically load-bearing (CLAUDE.md, STYLE_GUIDE §X). Every DRY fix above *relocates to
  one home*; none cuts a gap.
- **Apéndice H's exploratory content is not a YAGNI violation** — it is honestly self-labeled and
  nothing in §1–§7 depends on it. The only H findings above (S2, Y1, F1) are about *labeling and
  forward-pointers*, not about the existence of the material.
- **Capa-0/Capa-1 layering is not DRY.** The plain-prose "Ancla intuitiva" openers (L111, L219,
  L334, L522) followed by formal statements are intentional per §VII and were *not* counted as
  redundancy.

## Suggested execution order (lowest-risk value first)

1. **D3, K3, Y3, Y1, K1** — prose-only, no cross-ref/Coq risk. Immediate clarity gain.
2. **D2, D4, D5** — relocate-to-one-home; verify pointers, don't touch Coq wording.
3. **D1** — merge symbol tables; medium risk (map + inline pointers), high payoff.
4. **K2, Y2, F1** — table/appendix consolidation; check Coq-status rows.
5. **S1** — promote Proposición 12's statement into §4.5.5 (root-cause fix for the flow break).
6. **S3 (numbering)** — **last, dedicated pass, user-confirmed, with a number-map.** Highest
   desync risk; touches §6.4, Apéndice G headers, `sources/coq-verification-table.md`, and
   possibly Coq `.v` comments.
