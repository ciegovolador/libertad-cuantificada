# Independent verification pass — `manuscript/paper.md`

**Date:** 2026-07-30 · **Author:** Claude Code (read-only) · **Method:** verified each
claimed fix against the *current* text on disk (grep + section reads), not against any
review's self-report. No file except this one was written.

**Headline:** The two fix passes largely held. The `a_0,c_0,D` rename, the `N`→`R`
region-count fix, the ghost-symbol removals, and the (H1)–(H4) de-sprawl are all
**complete and grammatically clean** in the current file — I could not reproduce any of
the broken fragments the STYLE_AUDIT addendum described; they were genuinely repaired.
A handful of *structural* recommendations were never applied (not corruption), and I
found a few minor new items below.

---

## 1. Status by audit

### STYLE_AUDIT_2026-07-29 (+ addendum)

| Finding | Status | Evidence (line) |
|---|---|---|
| 2.3 rename `a_0,c_0→α_fast,β_fast`, `D→Δ_fast`, `ω→ω_cycle` | ✅ Full | `grep '\ba_0\b\|\bc_0\b'` → **0 hits**; all uses α/β/Δ_fast (835, 918, 958, 1481, 2114, 2861). `1D/2D`, `D_x`, `D_θ`, `Dḡ`, "D'Souza" all correctly untouched (637, 1184, 2383–2488). |
| Addendum: broken cut fragments ("Segundo:" sans "Primero:", unclosed parens, "rotacional\nreglas)") | ✅ Full | "Tres avisos… Primero:/Segundo:/Tercero:" all present & complete (602–608). Homónimo notes complete (2062, 2808). No stray fragment found. |
| 2.2 rename RR2 → "Reina Roja rotacional" + propagate | ✅ Full | `Reina Roja de reglas` → **0 hits**; 18× "rotacional"; Def 9 title (778), Prop 18 RR1/RR2 (807–810). |
| 1.2 homónimo notes → brief pointers | ✅ Full | 2 clean inline notes (2062, 2808) + pointers "ver Apéndice A" (756, 2746, 3221); Gurnee "espacio-J" kept as 1 sentence (1193). |
| "Verificación mecánica" trims | ✅ Full | Both now `*(Verificación mecánica: §6.4.)*` (964, 988), grammatically clean. |
| 1.5 delete "originalmente supuesta" (L59) | ✅ Full | `grep 'originalmente'` → 0 hits. |
| 1.1 acronym glosses (SGA, RSI, Σ, H2–H4) | ✅ Full | SGA gloss (2228), RSI gloss (2544), Σ gloss (1014, 2806), H2/H3/H4 named (657–663). |
| 2.1 S/C collision | ✅ (alt fix) | Not caligraphic as proposed; instead an explicit (a)/(b) prose disambiguation at 180. Ambiguity resolved by prose. |
| 4.1 min: rewrite Abstract L19–22 | ✅ Full | Line 20 now "condicional a hipótesis que **no se verifican** para la atención softmax real". |
| 4.1 medium: move §4.5.10 table *before* Teorema 1 | ⚠️ Not done | Table still at 1071, after the theorem/proof. Only the text fix (1) landed. Condicionalidad still surfaces late. |

### review/contradiction-clarity-audit.md

| Finding | Status | Evidence (line) |
|---|---|---|
| 3.1 `N` region-count ↔ need-vector collision → use `R` | ✅ Full | Region count now `R` everywhere (127, 976, 1048, 1082, 1587, 1601, 2181). Obs 9 title fixed to `R=2` (1082). No `N=2` region use remains. |
| 2.1 `F` (combustible) ghost symbol | ✅ Full | `grep combustible` → 0 hits; removed from L557 disclaimer. |
| 2.2 `A` de Lewin ghost | ✅ Full | Gone from L557; `B_Lewin` now has a real Apéndice A row (1488). |
| 1.2 Coq count 40→43, 7300→8070 | ✅ Full | L1431: "43 teorías, ~8070 líneas, 0 Admitted" (matches audit's actual counts). |
| 4.1 D6 referenced before definition | ✅ Full | Forward-pointer "(Apéndice E.1)" added at first ref (535). |
| 2.3 `LQ` never expanded | ✅ Full | "en el caso LQ (lineal-cuadrático, Proposición 8)" at 723. |
| 1.1 Corolario 1 labels: paper table ≠ `regimeFor()` code | ❌ Not addressed (code-side) | Out of paper scope; `analysis/build_continuacion_lab.py` still owns the mismatch. Paper table itself is correct. |
| 2.4 Proposición 1 missing | ❌ Not addressed | Still no Proposición 1 (cosmetic; global-counter note at 553 doesn't flag the gap). |

### consolidation-plan-2026-07-29 (Part B)

| Finding | Status | Evidence (line) |
|---|---|---|
| B-DRY-1 triple (H1)–(H4) warning in §4.5 | ✅ Substantially | Old "Aviso crítico" box + 4.5.11 "Aviso" box **gone**. Now one bullet-pointer (1037), one "Alcance condicional" box (1066–1069), and the canonical table+Conclusión (1071–1091). Light echo remains between the 1066 box and the 1091 Conclusión (see NEW-2). |
| B-DRY-2 §4.5.9/§4.5.11/§5 re-list same open holes | ⚠️ Partial | §4.5.11 now opens by deferring to "§5, ítems 1(a) y 1(c)" (1095–1096), but still restates the pasos-constantes/Hopf content locally. |
| B-KISS-1 §4.5.9 mega-bullet does 5 things | ❌ Not done | The "Dinámica lenta global" bullet (1040–1062) still packs m=2/m≥3 chaos + R=2/R≥3 multiplicity + 2 Coq cites + fluctuation-dissipation + V=C into one ~22-line bullet. |
| Part A (sources material, §5 item 6 staleness) | — | Out of scope here; §5 item 6 wording (1177) still says the m_P,m_E≥2 case is undone — mildly stale per plan A2, human call. |

---

## 2. NEW issues (not in any of the three reviews)

- **NEW-1 (readability regression, L20).** The Abstract's (H1)–(H4) caveat is now a
  ~90-word run-on with three nested dash/paren levels ("—**condicional a hipótesis que
  no se verifican…** (ver §4.5.10: … abiertas o falsas); verificadas solo en regímenes
  relajados (…)—, con protocolo…"). Grammatically valid, but the honest-scope fix made
  the single longest sentence in the Abstract. A reader hits it in the first paragraph.

- **NEW-2 (residual DRY echo, L1066 vs L1091).** After B-DRY-1's collapse, the
  "Alcance condicional" box (1066–1069) and the "Conclusión" (1091) still both assert
  "Teorema 1 es condicional… softmax no lo verifica" within 25 lines, straddling the
  table. Down from three boxes to two near-adjacent restatements — not the full "one
  authoritative statement" B-DRY-1 asked for.

- **NEW-3 (loose cross-ref, L2812).** "el régimen **Reina Roja de la Definición 9**"
  reads as if Def 9's name were "Reina Roja" simpliciter; Def 9 is now titled "Reina
  Roja **rotacional**". Not wrong (it's "the RR regime of Def 9"), but the only spot
  where the post-rename phrasing is slightly ambiguous. Cosmetic.

- **NEW-4 (minor, L1208 vs L2228).** "Symplectic Gradient Adjustment" is spelled out in
  full at 1208 (§5 item 9) *before* the "SGA" abbreviation+gloss is introduced at 2228
  (Apéndice H.1). The gloss exists, just not at true first mention. Cosmetic.

No unmatched `$…$`/`$$…$$` delimiters, no doubled words, no orphaned "Segundo:", no
dangling parens found anywhere in the file (odd-`$`-count lines 657/1174 etc. are
legitimate inline math soft-wrapped across a newline).

---

## 3. Prioritized "fix next" (by reader-facing damage)

1. **STYLE_AUDIT 4.1-medium — surface the condicionalidad before the proof.** The single
   highest-value item still open: a linear reader of Abstract→§4.5→Conclusión meets
   Teorema 1 as if it covers softmax, and only learns otherwise at the §4.5.10 table
   (1071) *after* the proof. Move/mirror the table's verdict into "Alcance del Teorema 1"
   (near 563). This is the substantive honesty gap, not a cosmetic one.
2. **NEW-2 — finish B-DRY-1.** Collapse the 1066 box into a one-line pointer so the
   §4.5.10 table+Conclusión is the sole authoritative statement. Cheap, removes the last
   real redundancy.
3. **NEW-1 — split the Abstract L20 run-on** into two sentences. First-paragraph
   readability; the fix that introduced it optimized honesty over flow.
4. **B-KISS-1 — split the §4.5.9 "Dinámica lenta global" bullet** (1040–1062); move the
   R=2/R≥3 + Popoviciu + V=C verification detail into §4.5.10, leave the one-line open
   status in §4.5.9.
5. **Contradiction 1.1 (code) — sync `regimeFor()` strings** in
   `analysis/build_continuacion_lab.py` to the (correct) paper Corolario 1 table, so the
   lab and paper show identical regime labels. Lowest reader-facing damage; only bites a
   reader cross-checking the interactive lab.

**Bottom line:** every mechanical/notation fix the three audits claimed is real and
correct in the current file — the addendum's account of itself checks out. What remains
is a small set of *structural* recommendations that were never applied (4.1-medium,
B-KISS-1, B-DRY-2) plus the four minor NEW items above. Nothing a reader hits is broken;
the top open item is placement of the softmax-scope honesty, not corruption.
