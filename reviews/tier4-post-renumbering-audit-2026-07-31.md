# Tier-4 post-renumbering audit — 2026-07-31

Read-only verification of the reading-order renumbering pass across `manuscript/paper.md`,
`sources/coq-verification-table.md`, and `coq/theories/BivectorLagrange.v`, plus the
memory/process files. Findings ranked by severity. Nothing here was edited.

## Findings

### MEDIUM — 1. paper.md §6.4 coverage line (lines 1447–1448): Observación sublist scrambled
The ⊢ list reads `Definiciones 1–4, Obs. 1, 7, 8, Props. 1, 2(iii–iv), 6, 14, 16–17, Lema 2, Obs. 9, 12`.
The **Props / Lemas / Defs all mapped correctly** (old `2,3,9–11,18`→new `1,2,14,16,17,6`; old ◐ `7–8`→new `5,7`; old Lema 1→Lema 2 — all verified against the old→new map). **Only the Observación sublist is wrong.**
- Old §6.4 ⊢ Obs were `1–1bis` and `9`; correct new mapping is `1, 7` and **`5`** (old Obs 9 = the H1/N=2 Hopfield result = new Obs 5).
- The authoritative `sources/coq-verification-table.md` row 33 confirms **Observación 5** (`HopfieldResidualInstability.v`, `H1ExactCriterionN2.v`) is ⊢, and rows no Obs 8/9/12.
- §6.4 instead **omits Obs 5** and lists **8, 9, 12** — the old "Obs. 9" was left un-remapped, and 8/12 are unsupported by the detailed table.
- Fix: reconcile the Obs sublist with the detailed table — restore `Obs. 5`; drop or justify `8, 9, 12`.

### MEDIUM — 2. sources/coq-verification-table.md line 15: stale inciso in Prop 2 note
Row header correctly renumbered to `Proposición 2(iii–iv)`, but the same cell's note still says
`3(i): ac≥0 ⊢, ac<0 probado sin autovalores reales`. The `3(i)` is the old number; should be `2(i)`.

### LOW — 3. NUCLEO.md: pervasively on the OLD numbering scheme
Only the single `1ter`→`Observación 8` fix (line 161) was applied; the rest was not touched. Representative stale refs:
- line 94: `Observación 9, Apéndice G.17` → should be `Observación 5, Apéndice G.20`
- line 98: `Proposiciones 12–13` (retroalimentación / criterio m=2) → new `10–11`
- line 99: `Proposición 14` (ortonormalidad) → new `15`
- line 100: `Proposiciones 15–16` / `Proposición 15` (Poincaré–Bendixson) → new `12–13` / `12`
- line 101: `Proposición 17` (medición) → new `8`; `Observación 7` → new `4`
- line 102: `Prop. 12(ii)` → new `Prop. 10(ii)`
This is a memory file, but it is the project's durable-facts index, so the stale numbers are actively
misleading for future sessions. Recommend a dedicated NUCLEO renumbering pass (or an explicit
"numbers are old-scheme / historical" disclaimer).

### LOW / borderline — 4. STYLE_GUIDE.md §XIII (lines 167, 271–274, 290)
Newly-added (this session) retrospective commentary that cites retired labels in **present tense**:
`el cuerpo usa "Proposición 12(i)" en §4.5.8` (now Prop 10), `RR1/RR2 (Proposición 18...)` (now Prop 6),
`Observación 1ter` (now Obs 8). Arguably intentional as a description of the pre-renumber pathology the
section documents, but "usa" is now literally false. Recommend past-tense framing or updating the example
numbers. The `1bis/1ter/3bis/7bis/G.3bis` list (line 292) is legitimately historical — leave it.

## Verified clean (no defect)
- **Body headers complete & monotone**: Definición 1–11, Observación 1–12, Proposición 1–17, Lema 1–3,
  Corolario 1–5, Teorema 1, Apéndice G.1–G.22 — no gaps, no duplicates, strictly increasing line order.
- **Apéndice G**: every `(Demostración: Apéndice G.N)` pointer matches its statement; G-sections map 1:1
  onto the 22 statements; old→new G renumber is internally consistent.
- **Semantic sample (>15 inline cites read at both ends)**: §4.5 forward-refs `Proposición 10(i)/(ii)`
  (lines 945/1015/1022/1037) correctly target new Prop 10 (A=½(Σ−Σᵀ), divergence bound); Poincaré–Bendixson
  refs `Proposición 12` (1124/1162/1414/1458) correct; §6.3 ledger (1276–1339) correct; coq-table rows
  14/16/17/5/6/7 all match their Coq-file content.
- **paper.md line 1126 `(G.12)`**: correctly tracks Teorema 1's appendix section (old G.9→new G.12). Any
  semantic oddity (pointing at Teorema 1 for a P–B caveat) is **pre-existing**, not a renumber defect.
- **No external "Proposition N of X" citations** exist — no risk of an external result being renumbered.
- **BivectorLagrange.v**: compiles clean — 0 `[Error]`, 0 `Admitted` (only benign `vm_compute-disabled` warnings).
- **Structure**: `**bold**` markers even (1440); `$$` even (96); the net +1 unmatched `(` is not associated
  with any broken construct in the changed hunks (pre-existing, from constructs like `1(a)` / half-open
  intervals) — benign. No content dropped in large hunks (spot-checked; all coherent renames).

## Confidence
**High** that the core renumbering — body statement headers, inline cross-references, and Apéndice G — is
correct and complete. The defects are confined to **derived/summary artifacts**: the paper's §6.4 Observación
sublist (Finding 1, the only one that touches the paper's claims), the coq-table `3(i)` note (Finding 2), and
the un-updated memory/process files (Findings 3–4).
