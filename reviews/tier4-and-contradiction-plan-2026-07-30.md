# Tier 4 renumbering plan + CONTRADICTION_AUDIT #5–14 triage (2026-07-30)

**Author:** Claude Code (opus), planning pass — **read-only** against live `manuscript/paper.md`
(3501 lines), `sources/coq-verification-table.md`, `coq/theories/*.v`. **Nothing edited, nothing
committed.** All line numbers freshly re-located by content today (the source reviews drifted
≈26 lines after today's edits). This file has two parts:

- **Part A** — verification ledger for `reviews/CONTRADICTION_AUDIT_2026-07-30.md` findings
  **#5–#11, #13, #14** (the nine not pre-settled this session). Findings #1, #2, #3 CONFIRMED
  and #4 (real-but-minor), #12 (stale/rejected) were settled before dispatch — not re-litigated here.
- **Part B** — the exact Tier-4 renumbering plan (old→new map + full propagation checklist +
  go/no-go), the deferred item from `reviews/consolidation-and-contradiction-plan-2026-07-30.md`
  Tier 4 / STYLE_GUIDE §XIII.

---

## PART A — Verification ledger (#5–#11, #13, #14)

**Result: 4 SURVIVE (#5, #6, #13, #14) · 5 REJECTED (#7, #8, #9, #10, #11).**

Format follows the Part-1 ledger of `consolidation-and-contradiction-plan-2026-07-30.md`.

| # | Verdict | Verified location(s) | Reasoning |
|---|---------|----------------------|-----------|
| **#5** Lema 2 cited for "contracción local en θ" | **SURVIVES (Major)** | cell at **L1078** (§4.5.10 (H1) row); Lema 2 stmt **L653–668**; Prop 4 stmt **L457–474** | Real miscitation. Lema 2 is titled *"regularidad y sensibilidad del equilibrio"* — it proves `x*∈C¹`, gives `D_θx*`, and that `ḡ∈C¹`. It does **not** prove `F` is a contraction, and "en θ" is wrong (contraction, when it exists, is in the state `x`, not in `θ`). The cell's own next clause already says *"La contracción local de la **Proposición 4** no implica globalidad"* — so the correct citation is Prop 4 (ρ(J)<1 at the fixed point), and the "(Lema 2)" tag contradicts it three words later. **Fix (wording only, keeps "Abierta"):** change "es una contracción local en θ (Lema 2)" → "es localmente una contracción cerca del equilibrio (Proposición 4)"; delete the now-redundant second sentence or keep one. Do **not** touch the (H1)=Abierta status. |
| **#6** Resumen "linealizado" vs §4.5 Alcance "LQ" | **SURVIVES (minor)** | Resumen **L22** ("núcleo linealizado (§4.5.7)"); Alcance **L577** ("caso LQ (Proposición 8)") | Same regime, two labels. The second closing regime matches on both sides ("cableado amortiguado" L23 / "régimen amortiguado" L578, both §4.5.7bis). Only the first differs: *linealizado/§4.5.7* vs *LQ/Prop 8*. Linearization → the LQ case, so not a contradiction, but the label swap plus "instancia" vs "régimen" is a genuine minor dissonance. **Fix:** harmonize to one term, e.g. Resumen → "el caso lineal-cuadrático (§4.5.7, Proposición 8)". Cosmetic, no cross-ref risk. |
| **#7** μ'/λ' ratio asserted without derivation | **REJECTED** | table cell **L348**; params defined §2.2 **L206–213**; gloss **L352–353** | The paper **already declares** this non-derived: the §2.2 **Nota (L213)** says verbatim *"Su relación no se deriva aquí —queda declarada como arquitectura de dos escalas—; ver §4.5.8 y §5."* L352–353 gives the heuristic reading (μ' installs as priors, competes with identity λ'). The ratio appears **only** at L348 (one heuristic knob→axis mapping cell, parallel to γ on the action route). It is never asserted as a derived dynamic quantity. Rejecting per CLAUDE.md/§X: this is an honestly-flagged design choice, not a contradiction — nothing to fix. |
| **#8** Λ=0 in Resumen without body caveats | **REJECTED** | Resumen **L99–101**; body **L480–489**, esp. **L1547** | The Resumen already hedges: *"Λ = 0 (exponente de Lyapunov) **en el régimen no lineal**"* (L100). The body **endorses** the ρ(J)=1 ↔ Λ=0 pairing it uses — L1547: *"|λ|=1 … y Λ=0 … son la misma"*. The Resumen never claims Λ partitions destinies (that's the L488 caveat), only that it is the nonlinear spectral-edge analog — exactly what the body affirms. Summary compression of an abstract, not a contradiction. |
| **#9** §5 item 1(c) omits Poincaré–Bendixson (isolated-equilibria) caveat | **REJECTED** | §5 item **L1164**; caveat **L1123–1127** (§4.5.11); §6.1 restatement **L1315–1317** | The omission is **deliberate and documented.** §4.5.11 (L1122–1127, six lines before §5) states the continuum-of-equilibria case and says explicitly *"Una tercera salvedad, **sin entrada propia en §5**: … la Proposición 15 declara explícitamente sin cubrir (G.9)."* The paper chose not to give it a §5 slot and says so. §5 item 1(c) is separately hedged ("parcialmente cerrado … a m≥3 sigue abierto") and concerns the m=2/m≥3 axis, not the continuum edge case. No oversimplification survives its own documentation. |
| **#10** "sin remedio" rhetorical overstatement | **REJECTED** | **L1229–1230**; precise twin at **L2307** | The clause is *"…SGA estabiliza precisamente el régimen rotacional A≠0 diagnosticado **aquí** sin remedio"* — the sentence's main verb says SGA **does** stabilize it; "aquí sin remedio" scopes to "diagnosed here without *our* remedy." The item's own title (L1226) is *"La Reina Roja rotacional ya tiene maquinaria externa, no explotada"* — its whole thesis is that external cures exist. The author's precise twin at L2307 reads *"diagnostica sin **ofrecer** remedio."* Coherent in context. (Optional one-word tightening L1230 → "sin remedio propio", not required.) |
| **#11** Prop 5 "semi-conjugación" vs "conjugación exacta" | **REJECTED (most interesting)** | abstract **L62**; §6.1 item 6 **L1305–1308**; item 9 **L1341–1344**; Prop 5 stmt **L1902**; Prop 14(iii) **L3105–3108** | The audit's premise — *"both describe Proposición 5"* — is **false.** The two phrasings cite **two different propositions**, correctly: (a) "semi-conjugación en el límite" is **Proposición 5** (T→0 limit, Apéndice F; stmt L1902 states it is *not* pointwise equality); (b) "umbral T★ de conjugación exacta" is **Proposición 14** (Apéndice L) — L1307 attributes T★ to Prop 14, and Prop 14(iii) at L3105–3108 proves `ψ∘G_att∘φ = F_CA` **exactly** for `T∈(0,T★)` under a rounding read, *"una semi-conjugación puntual, no sólo en el límite."* The abstract L62 cites **both** in one breath: *"(Proposición 5, Apéndice F; Proposición 14, Apéndice L)."* Two distinct, compatible theorems, attributed consistently throughout. Nothing to reconcile. |
| **#13** H.9′ prime-suffix label | **SURVIVES (minor; folds into Part B)** | **L2464** ("Lema (H.9', demostrado)"), refs **L2541, L2554, L2558** | The only prime-suffixed identifier in the paper. It is a **Lemma tag** (`Lema H.9'`), not a subsection header (the audit mislabels it "subsection"). Real member of the `bis`/`ter` suffix family → retire in the Part-B renumbering pass (it is one of the "modest" clean-ups; the Lema itself is unnumbered in the main sequence, so retiring the suffix means renaming it to a plain descriptive tag, e.g. "Lema del núcleo AC (Apéndice H)"). No statement-number cross-ref depends on "H.9'". |
| **#14** App C → H.15 forward reference | **SURVIVES (minor)** | in Obs 1ter (Apéndice C), **L1651**; target **H.15 at L2636** (~985 lines later) | Real and correct but extreme-distance forward reference from inside Apéndice C to Apéndice H.15. Cosmetic. **Fix:** soften to "(desarrollado como trasfondo más adelante, Apéndice H.15)" or drop the promise; no renumber needed. Related sibling refs at L196, L1948 also point at H.15 — harmless. |

**Most interesting call:** #11's rejection — the audit built a contradiction out of a misattribution
that the paper does not actually make; the abstract (L62) already names both propositions side by side.

---

## PART B — Tier-4 renumbering plan

### B.0 Scope and the three numbering axes (read first)

The paper carries **three independent numbering systems**. Tier 4 as scoped touches axes 1 and 2:

1. **Statement numbers** — `Definición/Observación/Proposición/Lema/Corolario/Teorema N`,
   a per-type global insertion counter. **This is the main renumber.**
2. **Apéndice G proof-section labels** — `G.1 … G.19` plus `G.1bis`, `G.1ter`, `G.3bis`.
   Referenced by `*(Demostración: Apéndice G.n.)*` pointers. Each G-header **embeds a statement
   name+number** that must track axis 1; the G.n labels themselves are also out of order
   (`G.3bis` sits between `G.4` and `G.5`, L2092).
3. **Subsection numbers** — `§4.5.x`, `H.x`. Stable **except** the `H.9'` anomaly (finding #13).

### B.1 Full statement inventory in reading order (front-to-back, body then appendices A→M; J deleted)

Exhaustive `grep -n` over the whole file. **49 numbered statements total.**

**Definición — 11 total.** Reading order (line): 1(131), 2(153), 3(236), 4(266), 5(378),
**7(585), 8(713), 9(799), 6(1746)**, 10(2794), 11(3209).

**Observación — 12 total** (incl. 1bis, 1ter). Reading order: 1(162), 2(280), 3(608),
**7(1015), 9(1083), 10(1092), 1bis(1624), 1ter(1636), 6(3126), 8(3146), 4(3264), 5(3289)**.

**Proposición — 17 total; NO "Proposición 1" exists** (confirmed genuine gap — Def/Obs/Lema all
start at 1, only Prop starts at 2). Reading order: 2(292), 3(405), 4(457), **6(720), 7(775),
18(828), 8(856), 17(1033), 5(1891), 12(2864), 13(2899), 15(2955), 16(2985), 9(3048), 14(3086),
10(3219), 11(3233)**.

**Lema — 3 total.** Reading order: **2(653), 1(1783)**, 3(2817).

**Corolario — 5 total.** Reading order: 1(430), **5(941), 2(2842), 4(2927), 3(3329)**.

**Teorema — 1 total.** 1(755). **No change.**

### B.2 Old→new map (new = 1..n in reading order)

| Type | Old → New (only changes shown) | Unchanged |
|------|--------------------------------|-----------|
| **Definición** | 7→6, 8→7, 9→8, 6→9 | 1–5, 10, 11 |
| **Observación** | 3→3*, 7→4, 9→5, 10→6, **1bis→7, 1ter→8**, 6→9, 8→10, 4→11, 5→12 | 1, 2 |
| **Proposición** | **2→1, 3→2, 4→3, 6→4, 7→5, 18→6, 8→7, 17→8, 5→9, 12→10, 13→11, 15→12, 16→13, 9→14, 14→15, 10→16, 11→17** | none |
| **Lema** | 1→2, 2→1 (swap) | 3 |
| **Corolario** | 5→2, 2→3, 4→4, 3→5 | 1 |
| **Teorema** | — | 1 |

\* Observación 3 keeps the number 3 by luck of position, but its **proof header is `G.3bis`** (L2092)
— see the `bis`/`ter` decision below.

**`bis`/`ter`/`H.9'` decision (checked against reading order, not assumed):**

- **Observación 1bis, 1ter do NOT sit next to Observación 1.** Obs 1 is at L162 (§2.1); 1bis/1ter
  are at L1624/1636 (Apéndice C). In reading order they are positions **7 and 8**, so a clean
  monotone reindex makes them **Observación 7 and 8**. **⚠ Semantic cost (Part-B flag F1):** the
  "1bis/1ter" suffix was chosen precisely to signal kinship with Obs 1 ("la conducta es atención"
  → its Price-selection and diachronic companions). Renumbering to 7/8 severs that visual tie.
  This is exactly the task's "content currently discussed together gets separated" risk. **Two options
  for the user:** (a) full monotone reindex → Obs 7, 8 (cleanest, kills the suffix family, but breaks
  the kinship cue — mitigate with a one-clause back-reference "(cf. Observación 1)"); (b) keep them
  adjacent by *moving* the Obs 1 block's companions — out of scope for a renumber. **Recommend (a).**
- **G.3bis (Obs 3's proof, L2092)** and the other `bis`/`ter` **G-labels** (G.1bis L2054, G.1ter L2058):
  once Obs 1bis→7 / 1ter→8, their proof sections should become plain `G.x` in sequence. This forces a
  **full G-section relabel** (axis 2) — G.1…G.19 renumbered to remove all `bis`/`ter` and to fix the
  `G.3bis`-after-`G.4` disorder. Every `*(Demostración: Apéndice G.n.)*` pointer must move with it.
- **H.9' (finding #13, L2464):** unnumbered in the main sequence; retire the prime by renaming the
  Lema to a descriptive tag. Independent of the statement renumber; can ride the same commit.

### B.3 Propagation checklist (exact, freshly grep'd today)

**Parity gate (grep -c, must be identical before AND after per §XII):**
`Proposición` 232 · `Observación` 61 · `Lema` 40 · `Corolario` 37 · `Definición/-es` 89 · `Teorema` 34.
Every `Proposición` and every `Observación` **number** changes, so essentially all inline cites of
those two types are touched — a placeholder-token pass is mandatory (see B.4), not naive sed.

**(a) Inline citation line numbers (body + appendices), by type** — from `grep -n`:

- **Proposición** (every number remaps): L37,42,44,52,55,62,63,217,218,222,247,292,329,391,405,441,457,477,509,513,554,562,564,569,577,606,624,629,630,644,690,720,735,739,741,744,746,748,750,759,765,775,808,809,826,828,849,856,864,879,900,930,931,942,948,972,981,1017,1024,1033,1039,1053,1057,1058,1068,1078,1126,1128,1164,1176,1193,1227,1244,1278,1283,1287,1296,1299,1303,1305,1308,1317,1320,1323,1331,1341,1430,1452,1490,1500,1501,1549,1615,1668,1768,1848,1852,1857,1877,1891,1910,1917,1923,1929,1933,1939,2029,2070,2075,2098,2100,2122,2131,2157,2170,2172,2216,2228,2230,2232,2239,2268,2271,2275,2303,2309,2310,2316,2319,2332,2345,2348,2354,2359,2363,2368,2372,2376,2383,2428,2477,2481,2531,2572,2585,2603,2608,2622,2624,2626,2630,2632,2636,2665,2682,2688,2696,2703,2723,2765,2786,2813,2843,2848,2849,2852,2854,2857,2858,2864,2872,2873,2877,2880,2887,2892,2894,2896,2897,2899,2900,2902,2919,2923,2928,2941,2946,2950,2955,2956,2985,2987,2991,3003,3032,3034,3040,3048,3049,3059,3069,3080,3086,3087,3100,3113,3127,3130,3137,3144,3193,3194,3202,3219,3233,3241,3282,3290,3297,3310,3321,3332,3333,3336,3342,3343,3344,3354,3357,3358,3367,3368 (includes the 17 bold statements).
- **Observación** (every number remaps): L25,31,36,124,162,193,194,280,580,581,608,647,739,741,747,749,998,1015,1058,1083,1092,1097,1114,1115,1118,1275,1278,1311,1322,1330,1556,1624,1636,1637,1644,1725,1952,2029,2048,2054,2058,2064,2092,2221,2249,2276,2281,2290,2564,2622,2630,2636,2752,3032,3126,3146,3211,3264,3289,3318,3353.
- **Definición** (only 6/7/8/9 remap — filter the list): L124,131,153,154,202,236,266,378,393,444,451,474,543,550,572,576,585,637,640,650,696,713,799,831,898,909,930,993,1009,1070,1293,1315,1389,1449,1485,1492,1495,1499,1516,1543,1555,1613,1627,1698,1746,2252,2307,2398,2399,2438,2440,2446,2505,2532,2534,2577,2622,2624,2628,2632,2650,2663,2794,2798,2803,2805,2810,2846,2872,2908,2924,2935,2938,2947,2967,3052,3065,3149,3150,3151,3171,3176,3179,3187,3209,3210,3211,3259,3265,3266,3271,3278.
- **Lema** (only 1↔2 swap): L569,643,653,675,709,756,797,922,1034,1036,1057,1078,1259,1296,1430,1450,1451,1503,1510,1767,1783,1804,1962,1974,1990,2113,2134,2225,2234,2634,2817,2845,2848,2856,2859,2867,2869,2881,2957,3034.
- **Corolario** (2/3/4/5 remap): L42,276,430,500,513,797,941,1040,1045,1058,1237,1283,1296,1314,1334,1503,1823,1863,1876,2096,2212,2377,2385,2842,2901,2927,2986,3035,3294,3302,3304,3329,3339,3351,3363,3364,3367.

**(b) Apéndice G proof headers (embed statement name+number) — all 22:** L2048 `G.1 Observación 1`,
L2054 `G.1bis Observación 1bis`, L2058 `G.1ter Observación 1ter`, L2064 `G.2 Observación 2`,
L2070 `G.3 Proposición 2`, L2075 `G.4 Proposición 3`, L2092 `G.3bis Observación 3`,
L2096 `G.5 Corolario 1`, L2100 `G.6 Proposición 4`, L2113 `G.7 Lema 2`, L2122 `G.8 Proposición 6`,
L2128 `G.9 Teorema 1`, L2157 `G.10 Proposición 7`, L2170 `G.11 Proposición 8`,
L2212 `G.12 Corolario 5`, L2221 `G.13 Observación 7`, L2228 `G.14 Proposición 17`,
L2234 `G.15 Lema 1`, L2239 `G.16 Proposición 5`, L2249 `G.17 Observación 9`,
L2268 `G.18 Proposición 18`, L2281 `G.19 Observación 10`. Each header's statement number must
update; and if the G-labels are made monotone (retiring bis/ter), every `Demostración: Apéndice G.n`
pointer in the body/appendices must move in lockstep (pointers appear e.g. at L668, L474/G.6, etc. —
grep `Apéndice G` before/after).

**(c) §6.1 contribution list (cites items by number):** L1259 (Teorema 1, Proposiciones 6–8, Lema 2),
L1275 (Observación 1), L1278 (Observación 2, Proposición 2), L1283 (Proposición 3, Corolario 1),
L1287 (Proposición 4), L1341 (Proposición 5), plus item-6/7 dense block L1299–1344 (Props 9–17,
Corolarios 3–4, Observaciones 5–7, etc.).

**(d) §6.4 Coq coverage summary (L1449–1450):** verbatim `Definiciones 1–4, Obs. 1–1ter, Props. 2,
3(iii–iv), 9–11, 18, Lema 1, Obs. 9, Obs. 10`. Under the new map this becomes
`Definiciones 1–4, Obs. 1–2 & 4–5 (was 1–1ter…), Props. 1, 2(iii–iv), 14–17, 6, Lema 2, Obs. 5, 6`
— i.e. must be rewritten by hand from the map (the compact ranges no longer stay contiguous; this is
itself a signal of how scrambled the current numbering is).

**(e) `sources/coq-verification-table.md`** — 20 statement references at L13–39: e.g. L14 `Proposición 2`,
L15 `Proposición 3(iii–iv), Corolario 1`, L17 `Proposición 5`, L18 `Lema 1`, L19 `Proposición 18`,
L20 `Lema 2`, L21 `Teorema 1`, L22 `Proposición 6`, L23 `Proposición 7`, L24 `Proposición 8`,
L25 `Proposición 9`, L26 `Proposición 10`, L27 `Proposición 11`, L30 `Lema 3`, L33/34/35/39 `Observación 9`.
**Note a pre-existing drift:** L13 says `Obs. 1–1bis` while §6.4 L1449 says `Obs. 1–1ter` — reconcile
during the pass.

**(f) Coq `.v` comments AND identifiers** (`coq/theories/`):
- **Comments** (safe, cosmetic): `Pursuit.v` L3–4,8,20,25,29,53 (Def 3–4, Obs 2, Prop 2);
  `LinearAttention.v` L11–37,57,90,115,158 (Prop 7, 8, Teorema 1, Lema 2); `PeriodicTable.v` L60 (Lema 1);
  `BivectorDiscreteSchurCohn.v` L5,9,19,131 (Prop 13); `ZeroDiagonalGammaLambda.v` L3,7,52,98,100
  (Prop 3, Def 3); `PotentialRotationalSplit.v` L10–11,43 (Prop 7, Def 9); `LQPotentialRotational.v` L3
  (Prop 8); `Continuation.v` L3,5 (Prop 3, Cor 1, Prop 4); `RelaxationContraction.v` L12 (Def 1).

### B.4 Risk flags (things that make a naive one-pass renumber unsafe)

- **F1 — Obs 1bis/1ter kinship (B.2 above).** Monotone reindex to Obs 7/8 severs the deliberate tie to
  Obs 1. **User judgment required.** Recommend reindex + a "(cf. Obs 1)" back-reference.
- **F2 — Coq identifiers encode statement numbers (NOT just comments).** Verified, contradicting the
  usual "descriptive names" assumption for this project:
  - `LinearAttention.v` L40/L178: **`Section Proposicion8` / `End Proposicion8`**.
  - `BivectorLagrange.v` L417 **`Section Corolario2LQ`**, L490 **`Section Proposicion13`**, and theorems
    **`prop9_i`, `prop9_ii`, `prop10_iii`, `prop13_det`, `prop13_tr`, `prop13_a`, `prop13_b`** (L325–515).
  Under the map these encode Prop 8→7, Prop 9→14, Prop 10→16, Prop 13→11, Cor 2→3. These are cosmetic to
  Coq (proof validity is name-independent) and are **not** cross-referenced by the paper, but leaving them
  desyncs the identifiers from the paper. **Decision needed:** rename in the same commit (safe — local
  `Section`/`Theorem` names, verify no cross-module `Require`/reference to `prop9_i` etc. first) or leave
  with a header note. Do **not** silently half-rename.
- **F3 — Total churn on the two largest types.** Every `Proposición` (17) and every `Observación` (12)
  number changes. A sequential find-replace **cascades collisions** (`Prop 2→1` then `Prop 3→2` re-hits
  the just-written "2"). **Mandatory:** a two-phase placeholder pass — map every `Tipo N` to a unique
  sentinel (`⟪PROP_2⟫`), then sentinels → final numbers — with the B.3 parity counts checked before/after.
- **F4 — §569 numbering-apology paragraph.** The renumber's purpose is to let this be deleted (L568–570:
  *"Numeración: los enunciados se numeran por contador global … por eso la Proposición 5 y el Lema 1 …
  aparecen más adelante"*). Delete it in the same commit; verify no pointer references it.
- **F5 — Two-count words.** §6.3 roadmap "trece apéndices" and any "N resultados" counts are not affected
  by statement renumber but re-verify they weren't keyed to old numbers.

### B.5 Go / No-Go

**GO — but explicitly NOT as a single manual find-replace, and best split into sub-passes.** Recommended
sequencing, all in **one commit** (per §XII, propagate fully or not at all):

1. **Low-churn types first (manual-safe):** Definición (4 changes), Lema (swap), Corolario (4) — small,
   localized, easy to eyeball with parity checks.
2. **High-churn types (scripted placeholder pass only):** Proposición (all 17) + Observación (all 12) via
   the F3 two-phase sentinel method; run the B.3 grep-c parity gate before and after.
3. **Axis-2 in the same commit:** relabel Apéndice G sections monotone (retire G.1bis/1ter/3bis), move every
   `Demostración: Apéndice G.n` pointer, retire `H.9'` (#13).
4. **Downstream artifacts:** rewrite §6.4 (L1449) and `sources/coq-verification-table.md` from the map by
   hand; update Coq comments; **decide F2** (rename Coq `Section`/theorem identifiers or add a header note).
5. **Delete the §569 apology (F4).**

**Blocking prerequisites before execution (need user sign-off):** (i) F1 — Obs 1bis/1ter → 7/8 vs keep;
(ii) F2 — rename Coq identifiers or not. Neither is mechanical.

**Do NOT execute now — this is plan-only.** Nothing in Part B cuts an honest gap-flag, open-problem, or
Coq-verified result: it is a pure address change (CLAUDE.md / STYLE_GUIDE §X preserved).
