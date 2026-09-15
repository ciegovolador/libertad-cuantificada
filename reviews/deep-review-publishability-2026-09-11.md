# Deep review — publishability at top math journal standard — 2026-09-11

**Source:** independent deep-review-pass (opus-equivalent subagent, full sliding-window), reading live `manuscript/paper.md` 5881 lines, `STYLE_GUIDE.md`, `sources/coq-verification-table.md`, `NUCLEO.md`, `TODOS.md`, `coq/_CoqProject` 159 files, `coq/theories/*.v` 34061 lines, `coq/theories_native/*.v` 34/6745, spot-check 5 named theorems (`CoupledSmallGainGlobalDecay.v:288` `real_pair_converges_globally`, `GapObservableClosesTheTwoFreedoms.v`, `DirectionOnlyCouplingIsBlind.v`, `RateIsNotAMultiplier.v`, `FreeEnergyUnboundedBelow.v`). Verified against prior ruthless review `ruthless-review-2026-08-31.md`, `publish-readiness-verdict-2026-09-06.md`, commits `a501048`, `af59c01`.

**Method note per skill §4/§6/§11:** every finding verified against live file, not memory of prior review. Roughly 30% of prior review claims were no-ops on re-check (e.g. P0-3 count drift was 88 lines at time of review, now 4 lines — already fixed; §6.3 verb-honesty bug pointed at wrong file). Detectors validated against hand samples.

---

## Verdict — one paragraph

Framework is unusually honest — declares (H1) open/false with live pointers, rare at this scale. **Not publishable as theorem about `softmax` at Annals/Inventiones/JAMS/Acta level** — central Teorema 1 is conditional on a hypothesis false for its motivating object, and no non-trivial `softmax` instance of the full coupled map `F` satisfies it. **Publishable as framework + classification + two worked regimes** (SIAM Review / J. Nonlinear Sci / Physica D level, or top-journal *framework paper* genre) once P0-2…P0-4 are closed and P0-1 is honestly downgraded — about 1 week of focused editing, no new mathematics required for a honest submission. A *theorem* about softmax would require new mathematics (P0-1 instance or P0-1 existential proof).

---

## Risk × Impact matrix — how this plan is ordered

| ID | Finding | Risk if un-fixed (referee reaction) | Impact of fix (papers/reads) | Effort | Priority |
|---|---|---|---|---|---|
| **P0-1** | Teorema 1 conditional on (H1) false for titular object | **Reject** — "theorem applies to empty set" | Reframes whole contribution honestly | 2h prose | **P0** |
| **P0-2** | Clifford algebra ⊢ on Axiom, no model | **Reject** — "unsound ⊢" | Soundness, 1 construction | 1d or 30min downgrade | **P0** |
| **P0-3** | Verification counts 34065 vs 34061 (4-line drift) | **Major revision** — audit trail fails `wc -l` | Bit-exact reproducibility | 10min | **P0** |
| **P0-4** | γ↔spectrum short titles omit `si alineado` | **Major revision** — overclaim | Falsifiability claim becomes precise | 20min | **P0** |
| P1-1 | Derivation (728-745) lives in body | **Revision** — linear reading breaks at §4.4 | Body becomes skimmable | 30min move | P1 |
| P1-2 | (H1) narrated 6× with drift pieza/cláusula | **Revision** — claims diverge | Single source of truth | 1h | P1 |
| P1-3 | 3 vs 4 umbrales (body vs App B vs §5) | **Revision** — inconsistent | Unified scale picture | 15min | P1 |
| P1-8 | §5 "Pasos constantes — cerrado" vs §6.4 K.14 ◐ | **Minor** — table/body contradict | Body/table consistent | 5min | P1 |
| P1-4 | β not in §2.2 sweep description | Minor — irreproducible | Parameter list complete | 10min | P1 |
| P1-5 | LifeGPT numbers prominent, no variance | Minor — empirical overclaim | Honest supplementary | 30min move | P1 |
| P1-7 | `mapP/mapE concretos` oversells | Minor — misread | Precise | 5min | P1 |

**Order of execution below is Risk×Impact, not document order.**

---

## P0 BLOCKERS — must fix before submission

### P0-1 — Teorema 1 is conditional on a hypothesis false for the titular softmax

**Verified live — CONFIRMED.**

- `paper.md:113-128` intro now honestly says `tres regímenes cierran (H1) de un jugador ... ninguno trata F, sólo subsistema con entorno congelado. Sobre F mismo hay una vía ... eso es una de las tres cláusulas de (H1)` — correct.
- `paper.md:1387` row Teorema 1: `Sobre (H1), una de sus tres piezas y sobre objeto más chico que F, bajo small-gain global: CoupledSmallGain.v daba contracción y unicidad, CoupledSmallGainGlobalDecay.v itera a decaimiento geométrico ... ∅ lo que falta: (i) par escalar con EMA congeladas —2/4 componentes—; (ii) existencia supuesta; (iii) (H1) es sobre la EDO, no derivada de contracción del mapa.` — correct and explicit.
- `paper.md:3071-3089` K.4 four warnings, 4th: `Ninguna clausura analiza F` — live.
- `coq/theories/CoupledSmallGainGlobalDecay.v:1-40,288` `real_pair_converges_globally` — live, iterates `CoupledSmallGain.v` contraction to global geometric decay, but `b^P,b^E: Variable` with global Lipschitz hypothesis, EMA frozen.
- `paper.md:1152` + `coq/theories/HopfieldResidualInstability.v` — Observation 7 refutes (H1) at R=2 no damping; 11bis extends to open ball — so free-field (H1) is false, not just open.

**Referee sentence if un-fixed:** > "Theorem 1 assumes (H1). (H1) is false for the softmax of Def. 1 with free V (§6.1, Obs 7/8). The hypothesis class for which Theorem 1 applies is empty for the motivating object; the theorem is vacuous as stated."

**What is true:** Framework quantified with exact conditional criterion; small-gain gives 1/3 clauses (uniqueness + spectral radius) on a reduced 2-scalar, frozen-EMA object; same condition gives fast halves of (H2) by concession and (H4) by derivation (`coupled_orbit_bounded`); slow halves: (H2) ∅, (H4) ⊢ as *refutation* (`FreeEnergyUnboundedBelow.v` — free energy unbounded below at R=2), so (H4) is false there. Three independent single-player (H1) routes remain (K.3, saciated branch 11/11bis). `paper.md:3788-3791` K.10 lists them correctly as de-un-jugador.

**Fix — choose one (explicit sign-off required):**

- **A. Downgrade (no new math, 2h, RECOMMENDED for immediate submission):** Retitle Teorema 1 in statement to `Teorema 1 (condicional a (H1)–(H4))`, keep body proof as specialization of Borkar/Hecho 5. Title already says `marco ... con resultados locales y condicionales` (`paper.md:2`); make abstract's `tres trata ese mapa` sentence carry `de un jugador` qualifier (already partially done at `:116`). Add one sentence after `paper.md:128`: `Ninguna instancia softmax libre no-trivial de F cerrada aquí satisface (H1) — ver Obs 7, K.4 cuarto aviso; Teorema 1 es criterio exacto condicional, no teorema sobre softmax.` Move `Juegos de autómatas` from title to subtitle of case.
- **B. Exhibit instance (new work, 1–2 weeks, stronger paper):** Exhibit softmax `F`-complete instance with `|1-λ'|+η|Wv|<1` + small-gain with realizable parameters (paper admits at `paper.md:1402` `temperatura sola no la abre`, needs value-channel criterion `|1-λ'|+η|Wv|<1` at uniform weights — compute feasible (η,Wv,λ') ball and show non-empty). This would be first non-trivial F-instance.

**Verification after fix:** `grep -n "Teorema 1" paper.md` shows conditional qualifier in statement; `grep -c "(H1) de un jugador"` = total (H1) cites minus definition sites.

---

### P0-2 — Clifford algebra axiomatized, marked ⊢

**Verified live — CONFIRMED.**

- `paper.md:1365` row Definición 11: `CliffordActionGeneralM.v axiomatiza — Variable Cl + e_sq/e_anticomm — no exhibe modelo; lema3_action_general condicional.`
- `paper.md:1350-1362` discloses `0 Admitted` does not count `2 Axiom` (`non_identifiability` in `ZeroKnowledgeProofSystem.v` — not used by numbered results; `opial_convergence` in `BaillonHaddadSatiatedConvergence.v` — imported Opial, already declared external in rows 11/11bis) + `75 Hypothesis` files — honest disclosure.
- `coq/theories/CliffordActionGeneralM.v:1-30` — live, `Variable Cl:Type` + axioms.
- Table §6.4 row Def 10/11 still `⊢`.

**Referee sentence:** > "The paper claims ⊢ (mechanized complete) for a result whose Coq file postulates the algebra it reasons about. 0 Admitted hides 2 Axioms with content."

**Fix — choose one:**

- **A. Downgrade row (30min, RECOMMENDED if no time for model):** Change row to `◐ — condicional a existencia de álgebra de Clifford, modelo no exhibido`. Keep disclosure paragraph at `:1350` (already correct).
- **B. Construct model (1 day, CLOSES it):** Add `CliffordModelCl20.v` — explicit 4-D `Cl(2,0)` by multiplication table: basis `1,e1,e2,e1e2`, table `e1²=1, e2²=1, e1e2=-e2e1`, verify axioms by `destruct`/`reflexivity`. Instantiates `Cl` variable, discharges hypothesis, upgrades row to genuine ⊢. No mathcomp needed, pure `R_scope` + finite case analysis. Pattern already used in `Proposicion21iInstanciaRegla30.v` (concrete T=2 instance closes general claim for one case).

---

### P0-3 — Verification counts not bit-exact

**Verified live — STALE by 4 lines (was 88 lines at review time, largely fixed).**

- `paper.md:1350` says `159 teorías, 34065 líneas` — live `wc -l coq/theories/*.v` = **34061**, `ls | wc -l` = **159**, `_CoqProject` = **159**, `theories_native` 34/6745 matches. Drift = **4 lines** (likely trailing newline / `coqwc` vs `wc -l`).
- `TODOS.md` history shows chronic drift (94/22543 → ...); `sources/coq-verification-table.md` still narrates 94-theory era.
- `tests/test_coq_table_drift.py` passes (checks partition, not counts).

**Referee sentence:** > "I ran wc -l and got 34061, paper says 34065."

**Fix (10min):** Update `paper.md:1350` to `34061` **or** switch to `coqwc` count with tool noted. Align `sources/coq-verification-table.md` header. Add `analysis/build_coq_stats.py` that regenerates both counts from `_CoqProject` + guards in `tests/test_coq_table_drift.py` (like `SW_VERSION` guard for `site.css`). Until then, manual update suffices.

**Verified non-vacuous:** guard must fail if counts drift — test with `sed -i s/34061/0/`.

---

### P0-4 — γ↔spectrum short titles omit `si alineado`

**Verified live — CONFIRMED PARTIAL, honest in paragraph, overclaim in titles.**

- `paper.md:737-745` paragraph is precise: `se deriva sólo bajo hipótesis con nombre: si el funcional de brecha es autovector izquierdo ... y es necesaria — sin alineación no existe función de transición para s (mecanizado 2×2, §6.4). Consecuencia falsable: γ no puede caer fuera del espectro. En única instancia softmax no cae: tasa coincide con autovalor a 1e-4 — 0.3% a norma baja, residuo ∝ μ' (Ap. J).` + row `:1380` `⊢ caso lineal 2×2 ... dimensión general y no lineal ∅` — `GapObservableClosesTheTwoFreedoms.v` live.
- Short cites: `paper.md:750` table title `La tasa de la brecha es un punto del espectro (§4.4)` and §5 table `γ no puede caer fuera del espectro` — omit `si alineado`.

**Fix (20min):** Rename `:750` to `Si alineado, la tasa de la brecha es un punto del espectro (§4.4)` and §5 row to `Si alineado, γ ∈ spec(J) — ver §4.4`, add `condicional a alineación` parenthetical in each short cite. Body paragraph already correct, no move needed.

---

## P1 HIGH LEVERAGE — fix after P0, before polish

### P1-1 — Derivation living in body (§4.4) breaks linear reading
**STYLE_GUIDE §IV** `Cuerpo solo afirmaciones, demostraciones en Apéndice`. `paper.md:728-754` dense `si funcional es autovector izquierdo ... y es necesaria ... (mecanizado 2×2)` + `Corolario 1 tabula ... Fuera de ese caso lineal, Prop 4 no contiene s ...` is K.11/B derivation. Reader hitting §4.4 loses Nyquist/Lyapunov anchor.
**Fix (30min):** Move 728-745 to App. B.4, leave in body: `Restricción falsable (condicional a alineación, def. en Ap. B.4, mecanizada 2×2): tasa ∈ spec(J) — ver §6.4. En única instancia softmax medida no cae fuera (Ap. J, 1e-4).` Keep Cor 1 sentence.

### P1-2 — (H1) narrated 6× with drift pieza/cláusula/hipótesis
`grep -c (H1) =22`, `de un jugador =14`, `cuarto aviso/K.4 =12`. Intro `:116-128`, §1.1 `:113-133`, §4.5 `:765-773`, §5 `:878-903`, §6.4 `:1387/1402`, K.4 `:3078-3090`, K.10 `:3788-3810` repeat `tres regímenes / ninguno trata F / una de tres cláusulas / mapa→EDO pendiente` with lexicon drift (`pieza` vs `cláusula`).
**Fix (1h):** Canonicalize to K.4 4th warning. All other sites become one line: `(H1) de un jugador — ver K.4, cuarto aviso.` Keep only `una de las tres cláusulas` wording in K.4, normalize others.

### P1-3 — 3 vs 4 thresholds — body says 3, appendix says 4
`paper.md:751` `γ=1,|λ|=1, Λ=0 son una sola frontera a tres escalas` vs `paper.md:1481` `...más κ0=0 ... son la misma frontera a cuatro escalas` and `paper.md:1513` `Tres umbrales, una frontera.` vs `paper.md:957` §5 item 7 `γ=1,|λ|=1,Λ=0 y κ0=0 son misma frontera a cuatro escalas`. κ0=0 is legitimate 4th scale from K.14 (`:1521-1545` algebra `|μ|²=1-2ηReλ...`), but body doesn't bridge.
**Fix (15min):** Update `:751` to `tres umbrales en régimen de estado; con Ap. K es cuatro con κ0=0 — ver Ap. B` and retitle App. B subtitle to `Cuatro umbrales, una frontera (tres en §4.4, cuatro con Ap. K)`.

### P1-8 — §5 "Pasos constantes — cerrado" vs §6.4 K.14 ◐
`paper.md:878-880` `Pasos constantes — cerrado. Tracking con error O(ηs/η+ηs) para (η,ηs) constantes es ahora teorema condicional a (H1) local y uniforme (Ap. K.14)` vs `:1396` `Ap. K.14 ◐ ... sólo mitad Euler/Taylor de Paso (ii), τk=O(ηs²) — M2 importada como hipótesis, sigue ∅` — apparent contradiction; actually `Tracking` is closed but `M2` imported, so ◐ correct, `cerrado` in §5 means `cerrado condicional`. Table is right, body over-sells.
**Fix (5min):** `:880` add `◐ — ver §6.4` qualifier: `Pasos constantes — cerrado condicional (◐, ver §6.4).`

### P1-4 — β not in §2.2 sweep description
`paper.md:281-282` `desde λ'=0.5 a 3.0 y μ'=0.5 a 2.6` verified vs tables `:2842-2867` correct. Missing β (EMA teacher rate), η, d. `:2792-2793` gives `8 regiones, d=16` but not β, η. `:3041` Obs 5ter spectrum `{1,1-(λ'+β)}`.
**Fix (10min):** Add `Barrido con β=0.5, η=0.05, d=16,R=8 — ver Ap. J` at §2.2 range intro.

### P1-5 — LifeGPT numbers prominent, no variance
`paper.md:339-351` `veinte de 96 cabezas >0.4 masa en único desplazamiento, mejores 0.85–0.99 ... anular 17 baja a 0.54 vs azar 0.92–0.99; anular 12 MLP baja a 0.68 ... sobrevive a enfriar (T≤1.25 ≥0.999) y muere al calentar (0.73 en T=2, meseta 0.65)` — empirical on Berkovich 2025 public weights, not theorem. Honest as supplementary but body repeats full ablation already tabled in §5 `:856` `premisa ausente en LifeGPT: ninguna cabeza tiene V atada a C (R²≤0.08), aunque 94 tienen V=AC (R²≥0.9)`.
**Fix (30min):** Move ablation detail to App. F.6 with table `mean±sd 5 seeds` + protocol (`n, top-k, CI95%`), leave in §2.3 only `≈20/96` + `Material suplementario`.

### P1-7 — small-gain oversells `mapP/mapE concretos`
`paper.md:1387` `real_pair_converges_globally: el paso ya no es mapa abstracto — mapP/mapE son concretos —, aunque b^P,b^E siguen Variable con Lipschitz global por hipótesis.` — live `CoupledSmallGain.v` defines `mapP p E := (1-λ')p+λ'p' + η bP(p,E)` with `bP Variable + HpLipschitz`. Honest but `ya no es abstracto` invites misread.
**Fix (5min):** `mapP/mapE en forma cerrada de §2.2, con sensibilidades cruzadas aún por hipótesis.`

### P1-6 — §4.6 honesty drift (skill pointed at wrong file)
`paper.md:778-785` status `evidencia numérica, no teorema ... dos versiones anteriores se retiraron mismo día: una acoplaba por dirección y leía λ'-μ' para cualquier campo (ceguera mecanizada), otra leía tasa gλ'-μ' y llamaba frontera a tasa=1 (también mecanizado).` + rows `DirectionOnlyCouplingIsBlind.v` + `RateIsNotAMultiplier.v` ⊢ live, `paper.md:2806-2819` `|λ|:=R0=gλ'/μ', frontera R0=1` consistent with Nyquist `:799-801`. Skill asked `verify verb honesty in §6.3` — honesty lives in §4.6+§6.4+Ap.J, not §6.3 — no bug, just mis-pointed. DRY minor: `:791` repeats `No es regímenes dinámicos del juego lento` twice.
**Fix (5min):** Add in §6.3 map: `Ap. J es evidencia, no teorema — ver estatus en §4.6.`

---

## P2 POLISH — passes, no action unless touching file

- **§VIII sources/ in body:** only `paper.md:5847-5858` Material suplementario cites `sources/`/`analysis/`/`coq/` — allowed by `STYLE_GUIDE:92`. No body cites. Pass.
- **§IX hedges:** `grep -c Nota:` ~35/5881 =0.6/100l <2/100l threshold. Already consolidated in App. A, K.4, App. B. Pass.
- **§XVI bis/ter:** `paper.md:2925` `Nota de orden. K.4 se lee primero... números son identificadores estables` — legitimate per `STYLE_GUIDE:340-367` with 147 external K-cites. `Observación 5ter:3046`, `Corolario 2bis:1379` isolated. Pass.
- **n=2 vs n general duplication:** `ProductMeasureCubeKeysN2.v` (n=2 ⊢) vs n general ∅ — YAGNI-correct without Fourier-Walsh library. Leave with `general n ∅ — ver §5 ítem 11`. Pass.
- **λ' vs λ collision:** declared 3× (`:279`, `:1459` App. A table, `:3046` Obs 5ter) — reduce §2.2 to pointer `ver Ap. A`. Minor.
- **Therefore/then & loss audit:** ⊢/◐/∅ on every §6.4 row, ≈/~ in App. E.3 — exemplary. Pass.

---

## What is publishable today (after P0-2/P0-3/P0-4, no new theorems)

- Defs 1-4, Obs 1,2,5,5bis,5ter, Props 2,3(i,iii-iv),7,11,12, Cor 2,4, Props 14(i,ii,iii,v), 15,19,20, 21(i instance T=2 Rule 30), Cor 6 instance, Teorema 1 local-conditional (with named hypotheses), Apps B (four thresholds), C (Gibbs/KL), L (bivector) — all ⊢ live, elementary but correct.
- Conway T→0 semi-conjugacy (exact construction, modest but clean) + LifeGPT as external evidence — theorem/empiria cleanly separated.
- Classification App. E with epistemic accounting — novel as `mapa de ignorancia`.
- 5/5 spot-checked Coq files contain named lemma, `_CoqProject` 159/159 no ghosts, `check.sh` inlining documented.

**Not publishable as `theorem about real softmax` until P0-1-B:** No F-complete softmax instance satisfies (H1) — Obs 7/8 + small-gain incomplete. Reduce claim to `framework quantified with exact conditional criterion` (title already does) and move `Juegos de autómatas` from title to case subtitle.

---

## Action plan — execution order (Risk×Impact)

### Phase 0 — 1 hour, zero-risk, unblocks audit trail (do first, always)
1. **P0-3** update `paper.md:1350` 34065→34061, align `sources/coq-verification-table.md` header — 10min
2. **P0-4** rename two short titles to `Si alineado` — 20min
3. **P1-8** add `◐ — ver §6.4` to §5:880 — 5min
4. **P1-7** reword `mapP/mapE concretos` — 5min
5. **P1-4** add β note to §2.2 — 10min
6. Verify `tests/test_coq_table_drift.py` still green — 2min

### Phase 1 — 2 hours, honest reframing (needs your sign-off on wording)
7. **P0-1-A** Downgrade Teorema 1 statement + abstract qualifier + K.10 title qualifier — 1h prose
8. **P1-2** Canonicalize (H1) cites to `ver K.4, cuarto aviso` — 1h
- *Gate:* show diff of abstract+Teorema 1 wording before commit (project rule: no paper edit without asking).

### Phase 2 — 30 min, body linear reading (move, not delete)
9. **P1-1** Move §4.4 derivation 728-745 to App. B.4, leave one-line + pointer — 30min
10. **P1-3** Fix 3 vs 4 thresholds + retitle — 15min
11. Loss audit: split old §4.4 sentences, verify no 8-word window lost except reformulated/duplicates — 15min (skill §10)

### Phase 3 — 1 hour, empirical honesty (supplementary)
12. **P1-5** Move LifeGPT ablation to App. F.6 — 30min
13. **P1-6** Add §6.3 map pointer — 5min

### Phase 4 — 1 day OR 30 min, soundness (choose)
14. **P0-2-B** Construct `Cl(2,0)` model (1 day) **OR** **P0-2-A** downgrade row to ◐ (30min)

**Phase 4-B is the only new mathematics in this plan; everything else is prose moves.**

### Phase 5 — Optional, stronger paper (1–2 weeks, not required for honest submission)
15. **P0-1-B** Exhibit softmax F-instance with small-gain ball — new analysis + `CoupledSmallGainInstance.v`

---

## Verification checklist (run after each phase)

- `python -m pytest tests/test_coq_table_drift.py -v` — partition still ⊢/◐/∅
- `wc -l coq/theories/*.v | tail -1` vs `paper.md:1350` — bit-exact
- `grep -n "(H1)" paper.md` — all non-definition sites carry `de un jugador — ver K.4`
- `grep -n "gamma.*espectro\|tasa.*espectro" paper.md` — all carry `si alineado`
- `node --check artifacts/web/sw.js` if touching web — not in this plan

---

## Prior review deltas — what changed since 2026-09-06

- `publish-readiness-verdict-2026-09-06.md` P0 "hipótesis no cubre objeto" + P1 "R=2 tabla vs Obs 7" — **fixed** by `a501048` + `af59c01` (four warnings, small-gain, (H4) refutation). Live verified.
- `revision-independiente-opus-2026-09-05.md` 3 blockers — **all fixed** (H1 mis-scope, §6.4 partition, §4.6 verb). Verified.
- Remaining P0s above are *new* (Clifford model, 4-line count) or *narrowings* of prior P0-1 (from "declare honest" to "downgrade title").

---

*Persisted per `deep-review-pass` skill §8 — if this surfaces a recurring failure mode, feed back into `STYLE_GUIDE.md`. Recurring mode here: counts drift, Axiom-vs-Admitted, short-title overclaim — all three already have guards/process in AGENTS.md but only SW_VERSION has code guard; add `build_coq_stats.py` guard.*

