# Consolidation plan — `manuscript/paper.md`

**Date:** 2026-07-29 · **Author:** Claude Code (read-only research pass) · **Scope:** planning only.
No file was edited. This document proposes changes for a human to review and apply.

---

## Prioritized summary (do this first, second, third)

1. **Apply Part A item 1** — the Proposición 12 (i-bis) refinement. It is proven,
   Coq-verified (`DisonanciaBlockSymmetry.v`), one-sentence-sized, strictly *narrows*
   an existing result, and has an exact insertion point (Apéndice L.2, right after
   Prop 12(i) at paper.md:2830). Lowest risk, highest readiness. Needs the standing
   rule honored: no Prop-12 edit without explicit user OK — so *propose the exact text
   and ask*, don't apply silently.
2. **Fix the (H1)–(H4) caution-sprawl in §4.5** (Part B, DRY/KISS finding #1) — the
   single most concrete simplification in the paper: the *same* scope-conditional
   warning is stated three times in §4.5 (4.5.9, 4.5.10, 4.5.11). Collapse to one.
   This is exactly the pattern STYLE_GUIDE §IX was written to catch, so it's a
   sanctioned cut, not a judgment call.
3. **Decide Part A item 2** (the disonancia thread) — a genuine human call: whether the
   now-*proven* negative result warrants a half-sentence precision edit to §5 item 6,
   or stays entirely sources-only. Everything else (Part A items 3–5) is
   leave-in-sources / no-paper-footprint and can be closed out quickly.

Everything below is detail for these three plus the smaller closeouts.

---

## Part A — new session material: apply / sources-only / human-decision

### A1. `proposicion-12-refinamiento-bloques-propios.md` → **APPLY** (with the standing Prop-12 ask)

Assessment confirmed: this is the safest, most paper-ready candidate.

- **What it adds:** not only $H$ (block-diagonal Hessian) but also the *diagonal blocks*
  $\Sigma_{ii}$ of $\Sigma$ are always symmetric; all antisymmetry of $J$ lives in the
  *cross* blocks $A_{ij}$, $i\neq j$. Consequence: the rule-level Red Queen can never
  arise from a player's self-feedback — it always requires effective coupling to another
  player. This strictly narrows where $A$ can live; it contradicts nothing.
- **Backing:** proven this session; the exact $2\times2$ algebraic fact behind it is
  Coq-verified in `coq/theories/DisonanciaBlockSymmetry.v` (0 Admitted, 3 Qed). The
  general smooth-$\mathcal F_i$ / $k>2$ case is standard algebra, not mechanized (the
  source file is explicit about this — honest scope).
- **Exact placement:** Apéndice L.2, immediately after Proposición 12 **(i)** which ends
  at `manuscript/paper.md:2830` (`> **(i)** $A=\tfrac12(\Sigma-\Sigma^\top)$: $H$ no aporta
  nada a la parte antisimétrica...`). Insert as inciso **(i-bis)** before **(ii)** at
  line 2835. The source file §4 already contains a paper-ready draft; use it as-is or
  lightly tightened. Do **not** promote it to a new Proposición (SOLID/KISS: it's a
  refinement of an existing statement, not a new responsibility).
- **Companion references already correct:** the Verificación table
  (`sources/coq-verification-table.md`, rows for `DisonanciaBlockSymmetry.v`) already
  logs this — no separate paper edit needed there beyond citing L.2 if the table is ever
  re-synced into the paper.
- **Caveat before applying:** CLAUDE.md + the source file both flag that *no change to
  Proposición 12 goes in without explicit approval*. So the action is: present the
  (i-bis) sentence to the user and get the go-ahead. Verdict: **APPLY, pending the
  explicit Prop-12 authorization the project requires.**

### A2. `disonancia-rango-ape-demostrado.md` + `disonancia-reglas.md` (§1–§9.8) → **HUMAN DECISION** (default: sources-only)

I read the full `disonancia-reglas.md` (§1–§9.8) and the follow-up proof file. This is a
self-contained investigation that ends in a *proven negative*: the $\mathbb R^4$
quadratic fast-layer construction structurally cannot produce two independent
oscillation frequencies under $S_J\equiv0$, because $\mathrm{rank}(A_{PE})\le1$ is forced
(chain: $J_{PP}=0 \wedge Q_P\neq0 \Rightarrow \det D_P=0 \Rightarrow \mathrm{rank}(J_{PE})\le1$,
and $A_{PE}=J_{PE}$ under full $S_J=0$). The hardest step is Coq-verified
(`CongruenceForcesSingular.v`, 0 Admitted, 8 Qed). The thread also contains a real
mid-course error caught and corrected in §8.2 (the earlier $A_{PP},A_{EE}\neq0$ claim was
false by Clairaut/Schwarz) — the source keeps the error visible with the correction
beside it, per project discipline.

**The tension (why this is a human call, not a guess):**

- The paper *already* carries a disonancia pointer at **§5 item 6** (paper.md:1184–1197).
  Its current wording says formalizing rule-dissonance "pediría una instancia LQ con
  $m_P,m_E\ge2$ ... y sólo entonces preguntar si una curva tipo Sethares mide algo real
  ... Ninguna parte de esto está hecha."
- That last clause is now *slightly stale*: the $m_P=m_E=2$ ($\mathbb R^4$) instance
  **was** built this session, and shown structurally unable to separate frequencies for
  any quadratic $\mathcal F_X$. The open remainder is narrower than item 6 implies:
  non-quadratic $\mathcal F_X$, or a 3D fast layer per player.
- Project precedent for "explored and closed" bookkeeping exists (Apéndice E ∅-cells;
  F.4 "Existencia de regla no es alcanzabilidad"; §5 items marked "no desarrollado"), so
  a one-line closed-negative note would be *in-pattern*.

**Tradeoff:** updating item 6 improves accuracy but risks dragging a large sources-only
side-thread (and its mid-course correction) toward the paper, against the "simplify /
YAGNI" goal. The negative result is not load-bearing for any paper claim.

**Recommendation:** **leave the full thread in `sources/`**; the one defensible paper
touch is a *half-sentence precision edit* to §5 item 6 — replace "Ninguna parte de esto
está hecha" with something like "El caso $m_P=m_E=2$ con capa rápida cuadrática se
exploró y no separa frecuencias por estructura; queda abierta la vía no-cuadrática o de
mayor dimensión." No import of the derivation, no new appendix. Present both options
(precision edit vs. no change) to the user; do **not** apply unprompted. This mirrors how
§5 item 6 was already handled once before (it was tightened from a generic phrasing to
the "$2\times2\Rightarrow$ single conjugate pair" version — see `disonancia-reglas.md`
§6 status note).

### A3. `calculo-lambda.md` §6 (S/C as data-or-function duality) → **SOURCES-ONLY**

§6 reframes existing paper vocabulary ($S$ as fast-layer function / slow-layer datum;
$C$ as read datum / acting operator) through the Curry-Howard/Church-encoding lens. The
source itself is explicit that this "no es una nueva demostración ni cambia ninguna
definición del paper — es una relectura del vocabulario ya existente," candidate for a
brief §2.1 note *or* `ciencias-sociales-computacionales.md`.

**Verdict: leave in sources (route it to `ciencias-sociales-computacionales.md`, which
already holds the $p$↔vector, $E$↔matrix framing).** Reason: it adds no claim the main
text uses, and §2.1 (paper.md:113) is already a tight Layer-1 anchor section; inserting a
lambda-calculus/Church aside there would be a KISS/YAGNI regression (an exploratory
tangent in the paper's most accessibility-critical section). One sentence, if the user
ever wants it, is the ceiling — but the paper does not need it.

### A4. `complejidad-combinatoria.md` §14 (Church + life2vec + Kalman-controllability) → **SOURCES-ONLY**

Your instinct is correct, verified. §14 is internal machinery of the disonancia
side-thread: it identifies the disonancia §9.3 rank computation as a "codimensión de
generación" / Kalman-controllability instance, and ties Church encoding + life2vec as
"the same §10 question in three disguises." It even carries its own late-session
correction (the $A_{PP}-A_{EE}$ functional it hinges on is identically zero by Clairaut).
This is scaffolding for a closed negative result, not a paper-facing claim.

**Verdict: sources-only, no paper footprint.** It depends on the disonancia thread (A2)
being paper-relevant, which it is not.

### A5. Coq files `DisonanciaBlockSymmetry.v` + `CongruenceForcesSingular.v` → noted, no independent paper treatment

Both exist on disk and are logged in `sources/coq-verification-table.md` (last two rows)
with honest ◐/⊢ status. `DisonanciaBlockSymmetry.v` backs A1; `CongruenceForcesSingular.v`
backs A2. No paper edit is needed for them beyond what A1 (if applied) and A2 (if the
precision edit is chosen) already cover. If A1 is applied, the L.2 pointer should read
`*(Verificación: `DisonanciaBlockSymmetry.v`.)*` in the sources table's style — but note
STYLE_GUIDE §VIII forbids citing repo file paths *in the paper body*; Coq file names are
only cited in §6.4's compact symbol summary and the external sources table, so keep any
paper-facing reference to the ⊢/◐ symbol, not the filename.

---

## Part B — simplification audit of `paper.md`

Checked against STYLE_GUIDE §VIII (author-bias/self-reference), §IX (caution-sprawl),
§X (fix-the-cause), §XI (orphan acronyms) so as not to re-flag settled decisions. Also
checked `reviews/content/PAPER_REORDER_PLAN.md`: the body order (§1–§6) and appendix
order were already audited and fixed 2026-07-10 — **I am not re-opening body/appendix
ordering.**

### DRY violations

**B-DRY-1 (strongest, high-confidence): triple (H1)–(H4) scope warning in §4.5.**
The identical caution — "Teorema 1 is conditional on (H1)–(H4); softmax does not verify
them; treat them as working conjectures" — is stated three times within a few paragraphs:
- `paper.md:1077–1084` — `> **Aviso crítico (alcance condicional).**`
- `paper.md:1106` — `**Conclusión**: La atención *softmax* **no verifica**...`
- `paper.md:1124` — `> **Aviso**: Todo lector que aplique el Teorema 1 ... **conjeturas de trabajo**...`
Plus the §4.5.9 bullet at `1048–1049` ("Hipótesis no verificadas para la instancia
softmax"). This is textbook STYLE_GUIDE §IX sprawl (the "Aviso crítico" / "conjetura de
trabajo" detector strings both fire here). **Fix:** keep one authoritative statement —
the §4.5.10 table + its "Conclusión" is the natural home since it carries the actual
per-hypothesis status — and delete the 4.5.9 "Aviso crítico" box and the 4.5.11 "Aviso"
box, replacing each with at most a one-line pointer. This removes ~15 lines and the
"sounds less sure of itself than its math is" effect §IX names.

**B-DRY-2 (medium-confidence): §4.5.9 and §4.5.11 both list the same open holes.**
§4.5.9 (`1050–1075`) lists open items "pasos constantes / dinámica lenta global /
instancia softmax"; §4.5.11 (`1108–1122`) re-lists "pasos constantes" and "filo de Hopf"
with the same citations (Kushner & Yin 2003; Kuznetsov 2004) — and §4.5.11 *itself admits
the duplication*: "ambos ya recogidos como problemas abiertos ... (§5, ítems 1(a) y 1(c))."
All three (4.5.9, 4.5.11, §5 item 1) restate the same open list. **Fix (KISS/DRY):** §5
item 1 is the canonical open-problems home; §4.5.9 should shrink to the proven/imported
ledger (which is its real job — SRP) and hand the *open* list to §5 by pointer; §4.5.11
can fold into §5 item 1 or become a two-line pointer. Lower confidence than B-DRY-1
because §4.5.11 also introduces one genuinely-local item (the Poincaré–Bendixson
continuum caveat, `1119–1122`) that has no §5 entry — that sentence should survive
wherever the consolidation lands.

**B-DRY-3 (flag only, likely intentional — do NOT cut without asking): the
"no se siente; se mide" motif.** Appears ~9 times: §3.2 title (`267`), §4.5.8 title
(`1001`), and lines `1271, 1278, 1318, 1406, 1982, 1984`. STYLE_GUIDE §IX's "declarative
phrase repeated per section is noise" *could* apply — but this reads as a deliberate
thematic throughline / mnemonic (the "mic-drop" reusable phrase STYLE_GUIDE §VI actively
endorses), not accreted hedging. **I am not confident this is a violation.** Flag for the
human: if it's the intended refrain, leave it; if the density feels like over-repetition,
the §4.5.8-title and §3.2-title uses are the load-bearing ones and the mid-prose
restatements (`1271, 1278, 1318, 1406`) are the trimmable ones.

### KISS violations

**B-KISS-1: the §4.5.9 "Dinámica lenta global" bullet does five things at once.**
`paper.md:1051–1073` is a single ~22-line bullet packing: (a) the $m=2$ vs $m\ge3$ chaos
threshold + Theocharis; (b) the $N=2$ vs $N\ge3$ softmax multiplicity story; (c) three
Coq file citations; (d) fluctuation-dissipation $Db(p)=\mathrm{Cov}_w(V,C)$; (e) the
$V=C$ autoattention generalization. That is an SRP violation inside one bullet — a reader
tracking "what's open in the slow dynamics" is handed a mini-survey of two unrelated
mechanisms. **Fix:** keep the one-sentence open-status claim in §4.5.9; move the
$N=2/N\ge3$ + Popoviciu + $V=C$ material (which is really *verification detail*, not an
open problem) to §4.5.10 or a footnote/appendix. This is the clearest "accreted over
time" spot in §4.5.

### YAGNI violations

**B-YAGNI-1: Apéndice H (paper.md:2224–2573, ~350 lines, H.1–H.14) is by its own
statement load-bearing for nothing.** Its intro says: "Nada en §2–§6 ni en ningún
apéndice anterior depende de este apéndice ni lo necesita." That is the definition of
YAGNI mass. **However** — it is *honestly bracketed* ("propuesta, no desarrollada"),
declared with status in §5 item 9, and the project deliberately keeps such
declared-status bridge catalogs (same regime as Apéndice M). So this is **not a
recommend-cut**; it's a **human-decision flag**: ~350 lines of zero-load-bearing bridges
is the single largest chunk a "simplify to one linear flow" pass could question. If the
user wants the paper leaner, the move is to trim the *weakest* H-entries (e.g. the long
DPO prose at `2565`, H.13) or demote the whole appendix to a short pointer + supplementary
file — not to delete silently. Present as an option, quantify the line count, let the
user decide. Same note applies, smaller scale, to Apéndice M (bivector coupling,
"conjetura, no resultado").

### Linear-flow breaks

**B-FLOW-1: none that aren't already handled.** I checked the obvious candidate —
Proposición 12 is *stated* in Apéndice L.2 (`2822`) but *cited* from §4.5.6 body
(`935, 1005, 1010, 1025`). Under this project's declared convention (body asserts,
appendix proves, pointers by name — STYLE_GUIDE §IV), that is intended, not a break; and
`PAPER_REORDER_PLAN.md` already verified all appendix pointers resolve by name, not
position. No reorder recommended. I found no place where the body requires a *later*
section's content to be understood mid-argument beyond these sanctioned appendix pointers.

---

## What I deliberately did NOT recommend

- No edit to `manuscript/paper.md` — this pass is read-only by instruction.
- No re-ordering of body or appendices — already audited/fixed 2026-07-10.
- No cut of Apéndice H or M outright — deliberately-kept declared-status material; flagged
  for human decision only.
- No import of the disonancia derivation or complejidad §14 machinery — not paper-facing.
- No touching the "se siente/se mide" motif without the user's call — likely intentional.

**Net:** one clean apply (A1, pending the Prop-12 ask), one clean DRY cut (B-DRY-1), and a
small set of human-decision calls (A2, B-DRY-2/3, B-KISS-1, B-YAGNI-1). Executing A1 +
B-DRY-1 alone already advances the "simplify, one linear flow" goal with near-zero risk.

---

## Response (2026-08-18)

**A2 — applied.** §5 item 6's closing clause replaced per the recommended text
("Ninguna parte de esto está hecha" → the $m_P=m_E=2$ closed-negative summary), found
during an unrelated deep-review pass and fixed with the user's explicit go-ahead that turn.

**A1 — applied 2026-08-18.** A fresh Coq-tracking audit that day independently re-found
this exact gap (`Proposición 10`, this document's "Proposición 12," renumbered
2026-08-07, had no Coq coverage tracked for its (i)/(i-bis) refinement). Presented to the
user with the exact §4 text, adapted from the general $k$-player notation here to the
paper's actual 2-player P/E notation for Proposición 10 (same math, matching surrounding
vocabulary); user gave explicit approval and it's now inserted as *(i-bis)* in
`manuscript/paper.md`, right after (i).

**A3, B-items** — not revisited this pass; out of scope for the 2026-08-18 review, which
focused on Coq-tracking accuracy, not the DRY/KISS/YAGNI findings here.
