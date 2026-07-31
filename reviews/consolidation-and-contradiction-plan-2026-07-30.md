# Unified implementation plan — consolidation + contradiction audits (2026-07-30)

**Author:** Claude Code (opus), planning pass — read-only against live `manuscript/paper.md`
(3532 lines). **Nothing edited.** This file merges two source reviews into one prioritized,
sequenced punch list:

- `reviews/consolidation-audit-2026-07-30.md` (DRY/KISS/YAGNI/SOLID; 15 findings D1–D5, K1–K3,
  S1–S3, Y1–Y3, F1). Three of its claims were independently spot-checked accurate by another
  instance (L565–567 numbering apology, Apéndice A/J duplicate, Prop 12 forward-ref from §4.5.8).
- `reviews/CONTRADICTION_AUDIT_2026-07-30.md` (contradiction/definition-before-use/clarity;
  17 findings C1–C4, M1–M8, m1–m7) — **an external artifact with no provenance in this session**,
  so **every finding was re-verified against the live paper before inclusion**, per the precedent
  of `reviews/coherence-review-2026-07-28.md` (which had wrong/overstated/already-resolved items).

All line numbers below are **re-verified against the current file today** (both source reviews had
drift of ±2 lines in places; corrected inline). Every item is tagged with its risk tier and Coq
exposure. This plan is the concrete application of **STYLE_GUIDE §XIII** ("Insertar Donde Conviene
Hoy Rompe la Lectura de Mañana") to this paper — not a restatement of the principle.

---

## Part 1 — Verification ledger for `CONTRADICTION_AUDIT` (17 findings)

**13 survive · 3 rejected outright · 1 partially rejected (finding real, proposed fix rejected).**

| # | Verdict | Verified location(s) | Note |
|---|---|---|---|
| **C1** | **SURVIVES** | Prop starts at **L289 (Prop 2)**; no "Proposición 1" anywhere | Numbering is **per-type**: `Definición 1` (L131), `Observación 1` (L162), `Lema 1` (L1794) all start at 1 — but **Proposición** starts at 2. So Proposición 1 is a genuine gap (removed/renumbered result), not a shared-counter artifact. **Root cause = numbering → folds into S3.** |
| **C2** | **SURVIVES** | Post-body roadmap **L1476–1480** | Claims "trece apéndices", lists only 12: referencia (A,I,J) + apoyo (B,C,D,E,F,G,H) + "al final, L y M". **K missing.** §6.3 **L1451** *does* carry K. Cheap **independent** prose fix (add K to the roadmap list) — not a renumber. |
| **C3** | **SURVIVES** | **L2056** (audit's line exact) | "Los Apéndices L y M (al final de este apéndice)" — factually wrong; L/M are separate appendices after G. Fix → "al final de estos apéndices" / "más adelante". Pure prose. |
| **C4** | **REJECTED (false positive — confirmed)** | Abstract **L24**; body **L645** (audit said ~647) | Not contradictory. **L643–645 is a single sentence**: "para … *softmax* real, el umbral sigue … sin verificar (y, en el único caso resuelto en forma cerrada, rota …)" — it *itself* distinguishes general-unverified from closed-form-broken, exactly as the abstract's parenthetical ("§4.5.10 da el estado exacto") does. Both passages consistently split general-open vs. one-instance-falsified. Pre-check confirmed. |
| **M1** | **SURVIVES = duplicate of consolidation K1** | **L186** (bold S/C two-readings block) | Same location and issue as K1. Merged below; K1's fix (compress + pointer to A) is the better of the two. |
| **M2** | **PARTIALLY REJECTED (collision real, fix rejected)** | homónimo note **L569**; App A row **L1502-area** | The H entropy-vs-Hessian collision is real, but it is **already** handled by the project's chosen §IX mechanism: a short homónimo note (L569) + both entries in App A. The audit's proposed fix — rename to `H_S`/`H_Θ` — is a **symbol rename touching the Coq-adjacent Hessian H** (Prop 12 / Apéndice L, ◐ in §6.4) and violates **STYLE_GUIDE §XII** ("un renombre se propaga a todo el documento o no se hace"). **Do not rename.** No action beyond D5's consistency check. |
| **M3** | **REJECTED (most interesting rejection beyond C4)** | App A **L1509** | Audit claims "the dictionary points only to F–G." **False:** the L1509 note already reads "… (régimen no lineal, Apéndices F–G) · Nota: no confundir con ρ; **Apéndice B**." B *is* cited. Residual (App E ordering-axis use, ~L1786) is marginal and not a structural gap. Reject. |
| **M4** | **SURVIVES (fold into D1)** | App A **L1501** | "Nota: 𝓕 ≠ Φ (potencial)" — the symbol Φ appears **only** here (grep: no other Φ in the paper; "potencial" as a *word* is used for S_J, but never the symbol Φ). Confusing dangling reference. Fix: drop the "≠ Φ (potencial)" clause. It lives in the App A table → do within D1. |
| **M5** | **SURVIVES (fold into D1)** | 𝔈 defined **L1718**, used **L2424, L3177**; absent from A (L1482–1521) and J (L2761–2790) | Confirmed empowerment 𝔈 is in **neither** symbol table. Fix: one 𝔈 row in the single/merged dictionary. Complementary to Y1 (empowerment consolidation). |
| **M6** | **SURVIVES (fold into D1)** | App J **L2770** | Γ ("covarianza cruzada … candidato a 'cultura'") only in J table + the γ≠Γ note (L2780); never instantiated. It **is** honestly labeled "(propuesta, no demostrada)". D1 already prescribes folding Γ into the merged A table — handle there, don't cut. |
| **M7** | **SURVIVES** | App I spans **L2653–2760**; grep confirms **no Price / Kripke** inside | Price equation used at Obs 1bis **L1635/1640** + proof **G.1bis L2066**; ref #87 L3495. Fix: add a Price entry to App I. Pure prose. |
| **M8** | **SURVIVES** | App I **L2653–2760**; Kripke used **L2018, L2462**; ref #57 L3465 | External proper name like Nash/GAN/Red Queen (all present in I). Fix: add a Kripke entry to App I. Pure prose. |
| **m1** | **REJECTED** | table **L254**, fig caption **L261**, prose **L270**, **L279**, **L932** | Audit claims "Zenón never reappears." **False:** it recurs at L279 ("distinguir Zenón de Reina Roja") and L932 ("Zenón de formas"). "Zenón/libre" is an intentional metaphor-name + field-name pairing (parallel to "Reina Roja/cautivo"), not an inconsistency. Reject. |
| **m2** | **SURVIVES** | abstract **L62** ("Proposición 5,"); location given only later at L566 | Prop 5 lives in Apéndice F; abstract cites it with no location. **Cheap independent fix** — add "(Apéndice F)" at L62. Does **not** require S3. |
| **m3** | **SURVIVES** | header **L2104** ("### G.3bis"), pointer **L610** | Genuine `bis` in the G-sequence. **Root cause = numbering → folds into S3.** |
| **m4** | **SURVIVES (corrected detail)** | F8 row **L1850**; caveat **L1868** | The `~` cell in F8 carries no inline qualifier; the m≥3 caveat is in the dense notes (L1868). *Audit detail corrected:* text excludes caos-acotado for **scalar m=1** (not "m=2"), and "`~` … vive enteramente en m≥3." Low-priority table fix (add a superscript to the cell). |
| **m5** | **SURVIVES** | use **L637** ("Reina Roja rotacional (Definición 9)"); def **L797** | ~160-line forward reference. **Cheap independent fix** — extend the L637 pointer to "… ver Definición 9, §4.5.5". Does **not** require S3. |
| **m6** | **SURVIVES but DEFER (author math judgment)** | **L766** | "con probabilidad de enganche positiva" appeals to a Benaïm-1999-style capture notion; Hecho 5 (Borkar) gives a.s. convergence to chain-transitive sets, not capture-probability. This is a **rigor/epistemic** question, not a prose cleanup — do **not** silently reword (per CLAUDE.md/§X, don't touch epistemic content without checking the cited framework). Flag for the user; not scheduled below. |
| **m7** | **SURVIVES (trivial)** | **L654** (audit said 653) | `D_θ x^*(θ)` in Lema 2 with no "D_θ = Jacobiano respecto de θ" gloss. Fix: add a 4-word parenthetical at first use. Very low risk. |

---

## Part 2 — Merged, deduplicated punch list

Deduplications applied (each appears **once**):

- **M1 ≡ K1** — the §2.1 bold S/C two-readings block (L186). One item (**K1/M1**).
- **M4, M5, M6 → D1** — all three are symbol-table content; D1 (merge A/J into one dictionary) is
  their single home. Handled *inside* D1, not as separate structural edits.
- **C1, m3 → S3** — the missing Proposición 1 and the `G.3bis` suffix are the *same root cause*
  as S3 (global-counter numbering). Fixed in the one renumbering pass, not piecemeal.
- **m2, m5, C2** — symptoms of the numbering scheme but **each has a cheap independent
  pointer/location fix** that does *not* require renumbering; kept as standalone Tier-1 items
  (assessment below).

**Assessment the task asked for — are C1 / C2 / m3 / m5 / Definición-9 / consolidation-S3 one root cause?**
- **C1 (missing Prop 1) + m3 (G.3bis) + S3 = YES, same root** (per-type global counter, closed to
  clean insertion). Fix together in the **one dedicated renumbering pass** — a partial renumber
  desyncs cross-refs worse than none (§XII).
- **C2 (K orphaned in roadmap) = INDEPENDENT.** It is a missing *item in a prose list*, not a
  numbering artifact. Fix now (Tier 1).
- **m2 (Prop 5 in abstract) = INDEPENDENT of S3.** Adding "(Apéndice F)" resolves it regardless of
  whether Propositions are ever renumbered.
- **m5 (Definición 9 forward-ref) = INDEPENDENT of S3.** It is a reading-order gap inside §4.5,
  fixed by extending the L637 pointer; the *number* 9 is not the problem.

**Merged distinct count: 24 action items** (15 consolidation + 9 contradiction-unique standalone;
M4/M5/M6 absorbed by D1, M1 by K1, C1/m3 by S3), **3 rejected** (C4, M3, m1), **1 fix-rejected**
(M2), **1 deferred for author math judgment** (m6).

---

## Part 3 — Sequenced execution (lowest risk first; project convention + STYLE_GUIDE §XII/§XIII)

### Tier 1 — Pure prose, no cross-reference or Coq impact (do first)
Each is a self-contained edit; re-read the *whole* sentence after each cut per **§XII** (count
opened/closed parens & italics in the touched range).

1. **C3** — L2056: "al final de este apéndice" → "al final de estos apéndices". Factual fix.
2. **m2** — L62: append "(Apéndice F)" after "Proposición 5" in the abstract.
3. **m5** — L637: extend to "… la Reina Roja rotacional (Definición 9, §4.5.5) …".
4. **m7** — L654: add "(el Jacobiano respecto de θ)" at first use of `D_θ`.
5. **C2** — L1476–1480: add **K** to the roadmap ("… B, C, D, E, F, G, H **y K** …" or a Hopf
   phrase), so the handover names all 13. Verify the count word "trece" then matches.
6. **M7** — add a **Price (1970)** entry to Apéndice I (L2653–2760), styled like the Nash/GAN rows.
7. **M8** — add a **Kripke (1982) / subdeterminación** entry to Apéndice I.
8. **m4** — L1850: add a superscript to the F8 `~` cell keyed to the L1868 note (m≥3 caveat).
9. **Consolidation D3** (demote the F.5/§6.3 "no se siente; se mide" echoes to pointers),
   **K3** (state the Corolario-5 not-tight caveat once, L936–950), **Y3** (replace "primera
   mención en el texto", L1301/L1335, with a content phrase — §VIII), **Y1** (consolidate 𝔈 prose
   into Apéndice D, L.3/H.8 point to it — pairs with M5), **K1/M1** (compress the L186 bold S/C
   block to one sentence + "ver Apéndice A"; **verify A has an S/C-two-readings row** or add it).

### Tier 2 — Relocate-to-one-home (verify pointers; do not touch Coq wording)
10. **Consolidation D2** — designate §5 as the single home of the open-problem list; collapse the
    §4.5.9/§4.5.11 accounting; remove the duplicate "Alcance condicional" box at L1071. Verify no
    inline "(§4.5.9)"/"(§4.5.11)" pointer orphaned.
11. **Consolidation D4** — state "(H1) falsa en forma cerrada" once as result (Obs 9), once in the
    abstract, once in §5; L645/L1122 restatements become "… es falsa ahí, Observación 9."
    **⚠ Coq:** Obs 9 / G.17 is verified — leave its wording **byte-identical**; only delete restatements.
12. **Consolidation D5** — audit body `≠`/`Nota:` markers against "does App A already cover this
    pair?"; delete inline duplicates (largely auto-resolved once D1 lands). Includes the M2
    consistency check (leave the H homónimo note as the single short form).
13. **Consolidation Y2** — tighten §6.1 item 7 (L1334–1347) to its proved facts.
    **⚠ Coq:** Prop 10/11 are ⊢ — keep numbers/wording.

### Tier 3 — Structural, touches cross-references (`grep -c` before **and** after, per §XII)
14. **Consolidation D1** — merge Apéndice A + J into one dictionary; keep **A** as the home;
    fold J-only rows in. **This absorbs M4** (drop the ≠Φ clause), **M5** (add the 𝔈 row), **M6**
    (fold the Γ row, keep its "propuesta, no demostrada" label). Delete J + its §6.3 map entry
    (L1448–1450). **Verify** the inline "ver Apéndice A" pointers (L569, L756, L775, L2746, L2839,
    L2900, L3221) still resolve; no Coq claim references J. **User confirm** — J's late placement
    was a deliberate §6.3 reading-map decision.
15. **Consolidation K2** — replace the two near-parallel route tables (L957–968, L989–998) with one
    comparison table. **⚠ Coq:** preserve each row's "(Verificación mecánica: §6.4)" status exactly
    (L983, L1007).
16. **Consolidation S2** — relabel the proved lemmas inside Apéndice H (L2477, L2563, L2598) as
    "(demostrado)" in place (option a, low risk); or move to L (option b, updates L553/L1187/L1189).
17. **Consolidation F1** — make §2.1's fixed-repertoire assumption (L190–191) self-contained; cite
    H.15 only as the background channel. **⚠** Obs 1ter/Obs 3 are Coq-adjacent — keep their wording.
18. **Consolidation S1** — promote the *statement* of Proposición 12(i) into §4.5.5 (next to Prop 7),
    leaving the *proof* in Apéndice L (the §III/§IV affirms/proves split). This is the §XIII
    root-cause fix for the §4.5.8 forward-dependence. **⚠ Coq/§XII high:** Prop 12 is cited at ~10
    sites (L943, L1013, L1018, L1033, L1034, L1502, L2244, L2360, L3341) — `grep -c "Proposición 12"`
    before/after must match; Prop 7/8 are ◐ in §6.4.

### Tier 4 — LAST · dedicated pass · **requires separate user confirmation**
19. **Consolidation S3 (+ C1 + m3)** — renumber statements per-type in order of appearance
    (Proposición 1..n starting at the current Prop 2, retiring `1bis`/`1ter`/`3bis`/`7bis`/`G.3bis`),
    then delete the L565–567 apology footnote (§VIII/§XIII: if the text must explain its numbering,
    the numbering failed). **This is the single home for C1 (missing Prop 1) and m3 (G.3bis).**
    **⚠ Highest desync risk.** Must propagate to: every inline "(Proposición N)"; every
    "*(Demostración: Apéndice G.n.)*" pointer + matching G-header; §6.1 by-number contribution list;
    **§6.4 Coq table (L1463–1465)**; **`sources/coq-verification-table.md`**; and any Coq `.v`
    theory names/comments that reference statement numbers. Build a before/after number-map; do it
    as its own commit; **do not fold into any other edit.**

### Not scheduled (flag to user)
- **m6** (L766) — rigor question about "probabilidad de enganche positiva" vs. Hecho 5's guarantee.
  Needs author judgment on the cited framework; not a mechanical fix.

---

## Part 4 — Coq / cross-reference exposure summary (never weaken a verified statement)

| Item | Exposure | Guardrail |
|---|---|---|
| **D4** | Obs 9 / G.17 (⊢, 0 admits) | Delete restatements only; Obs 9 wording byte-identical. |
| **K2** | route tables → §6.4 rows | Preserve each "(Verificación mecánica: §6.4)" status. |
| **S1** | Prop 12 (Prop 7/8 ◐) | 10 cite-sites; `grep -c` before/after; proof stays in L. |
| **Y2** | Prop 10/11 (⊢) | Keep numbers + wording. |
| **M2** | Hessian H = Coq Prop 12 | **Reason the rename is rejected** — a partial rename would desync (§XII). |
| **S3** | §6.4 table, G-headers, `sources/coq-verification-table.md`, `.v` comments | Full propagation or don't do it (§XII). User-confirmed, number-map, own commit. |

Every DRY/consolidation fix above **relocates to one home; none cuts** an honest gap-flag,
open-problem statement, or Coq result (CLAUDE.md / STYLE_GUIDE §X). Rejected findings (C4, M3, m1)
and the rejected M2 fix are excluded from the schedule.

---

## Recommended first three steps
1. **C3** (L2056) — fix the factual "al final de este apéndice" pointer.
2. **Tier-1 pointer/glossary batch** — m2 (Prop 5→App F), m5 (Def 9 pointer), C2 (K in roadmap),
   m7 (D_θ gloss), M7 (Price), M8 (Kripke). All pure prose, zero cross-ref risk.
3. **Consolidation prose set** — D3, K3, Y3, Y1, K1/M1 (one-home prose; verify App A gains the
   S/C-two-readings row before compressing L186).
