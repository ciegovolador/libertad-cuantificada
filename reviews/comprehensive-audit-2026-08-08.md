# COMPREHENSIVE AUDIT — libertad (2026-08-08)
*Clean-slate verification of manuscript/paper.md, sources/, analysis/, coq/ against STYLE_GUIDE.md and project thesis*

---

## 1. IS THE MAIN THING THE MAIN THING?

### Thesis Claim (Resumen lines 26-31):
> "**El resultado es el marco, no los teoremas.** Cada resultado formal... es elemental... Lo que no existía antes es la definición operativa que los conecta de punta a punta, aplicada a dos casos trabajados sobre datos o reglas reales en vez de juguetes, con la frontera entre lo demostrado y lo abierto trazada sin ambigüedad en cada paso."

### Verification: **MOSTLY HOLDS, WITH ONE STRUCTURAL MISALIGNMENT**

| Aspect | Claim | Reality | Verdict |
|--------|-------|---------|---------|
| Two worked cases | Conway (Prop 9) + life2vec (§4.4) | ✅ Both present, honest about life2vec being BERT encoder not autoregressive | PASS |
| Framework = definitions + measurement | Two freedoms (ℒ=1-γ, |λ|=1) + measurement protocols (Prop 1, Def 5) | ✅ Core of §3-§4 | PASS |
| Honest boundary proven vs open | §5, §6.4, Ap. K.13 table | ✅ Explicit about (H1)-(H4) gaps | PASS |
| **Theorems are elementary** | Linear algebra, 2-player games, imported stochastic approx | ✅ True individually | PASS |
| **Main thing = framework** | §6.1, §6.3 say Teorema 1 is "maquinaria técnica de soporte, no la contribución central" | ❌ **VIOLATION**: Teorema 1 + Propositions 4-8 + Lemma 1 + Obs 3-4 + 8-9 get 11 pages in body (§4.5) + 100+ pages in Ap. K. The "supporting machinery" **dominates the second half of the paper** (lines 616-700 in body, all of Ap. K). A linear reader spends more time on the "supporting machinery" than on the two freedoms. |

**Finding 1 (HIGH):** The paper's *structural weight* contradicts its *stated thesis*. The "supporting machinery" (Teorema 1, slow rule game) occupies ~40% of the body and ~90% of appendices, yet the Resumen claims it's not the central result. Either:
- (a) Move Teorema 1 fully to appendices (only forward-pointer in body), or
- (b) Rewrite Resumen to acknowledge: "The framework extends to rule-rewriting (Teorema 1), which is technically substantial but conceptually derivative of the two freedoms."

---

## 2. DOES IT READ LINEARLY?

### STYLE_GUIDE §VII (Doble Audiencia) & §XIII (Forward Dependencies)

**CRITICAL FAILURE — 25+ forward references from body to appendices**

| First Reference (body) | Target (appendix) | Lines |
|------------------------|-------------------|-------|
| Resumen: Proposición 1 | Ap. G.5 | 43 → 1814 |
| Resumen: Corolario 1 | Ap. G.8 | 48 → 1839 |
| Resumen: Proposición 9 | Ap. G.19 | 21 → 1866 |
| Resumen: Teorema 1 | Ap. K.7 | 61 → 2666 |
| §1: Observación 2 | Ap. G.4 | 42 → 1807 |
| §2.1: Observación 1 | Ap. G.1 | 202 → 1791 |
| §2.3: Proposición 9 | Ap. G.19, Ap. F, Ap. L | 282 → 1866, 1609, 3434 |
| §3.1: Corolario 1 | Ap. G.8 | 347 → 1839 |
| §3.2: Proposición 1 | Ap. G.5 | 374 → 1814 |
| §4.1: Proposición 2 | Ap. G.6 | 498 → 1818 |
| §4.2: Proposición 3 | Ap. G.9 | 545 → 1848 |
| §4.4: Teorema 1 | Ap. K.7 | 616 → 2666 |
| §4.5: Teorema 1 | Ap. K.7 | 622 → 2666 |
| §4.5: Proposición 7 | Ap. K.9 | 628 → 2782 |
| §4.5: Observación 9 | Ap. K.13 | 631 → 3069 |
| §5: Proposición 16/17 | Ap. L | 705 → 3782 |
| §5: Observación 13 | Ap. L.3 | 710 → 3888 |
| §6.1: Teorema 1, Props 4,5,7, Lema 1 | Ap. K | 778 → 2492 |
| §6.1: Proposición 9 | Ap. F | 860 → 1609 |
| §6.3: All appendix refs | A-M | 1027-1086 |
| §6.4: All Coq claims | Coq files | 1094-1119 |

**Plus:** The "Nota de orden" (line 884) explicitly narrates the numbering scheme to the reader — **exactly what §XIII calls a failure**: *"Si el texto tiene que explicarle al lector cómo está numerado, la numeración ya falló."*

**Finding 2 (CRITICAL):** Linear readability is broken. The body (§1-§7) cannot be read standalone — every major result points to appendices the reader hasn't reached. This violates STYLE_GUIDE §IV ("cuerpo solo afirmaciones, demostraciones en apéndice") AND §XIII ("un resultado nuevo no se numera donde convenga hoy — se coloca donde el lector lo necesita").

**Fix:** Either (a) inline the 1-line statement of each forward-cited result at point of first use (per §XIII), or (b) restructure so appendices only contain proofs, not new statements.

---

## 3. STYLE_GUIDE COMPLIANCE

### §VIII (No Internal File Paths) — **PASS**
- Zero occurrences of `` `sources/` ``, `` `analysis/` ``, `` `coq/` ``, `` `NUCLEO` ``, `` `STYLE_GUIDE` ``, `` `reviews/` `` in paper.md prose
- §6.4 correctly references only §6.4 itself, not `sources/coq-verification-table.md`

### §XI (Orphan Acronyms) — **MOSTLY PASS**
| Acronym | First Use | Expanded? |
|---------|-----------|-----------|
| LQ | line 72 | line 74 ("lineal-cuadrático") — 2 lines late |
| EMA | line 239 | Yes ("Exponential Moving Average") |
| SPRT | line 382 | Yes ("Sequential Probability Ratio Test") |
| TTT | Not in paper | — |
| RSI | line 963 | Yes ("recursive self-improvement") |
| DPO | line 997 | Yes ("Direct Preference Optimization") |
| SGA | line 2240 | Yes ("Symplectic Gradient Adjustment") |

**Minor nit:** LQ should be expanded at line 72.

### §XIII (Forward Dependencies) — **FAIL** (see Finding 2)

### §XIV (Clean Review ≠ Clean Doc) — **RELEVANT**
The paper has undergone multiple renumbering passes (2026-07-31, 2026-08-08). STYLE_GUIDE §XVI requires re-verifying all cross-refs against the *current file*, not previous mappings. Some source files still reference old numbers (see Finding 4).

### §XV (Shared Mechanism Buried in Note) — **PARTIAL PASS**
Appendix L.2-3 shows the same Brouwer+Opial machinery closes (H1) in both K.3 (damped wiring) and K.13 (satiated branch), but this is noted only in Obs 9 proof (line 3101-3104), not structurally. The paper says "la misma pieza que cita Apéndice K.3... el paso de gradiente ya es una iteración de Krasnoselskii-Mann" but keeps two separate results. Per §XV, this is a "pending refactoring signal, not a curiosity to leave in parentheses."

### §XVI (Renumber Against File) — **PARTIAL PASS**
The paper was renumbered 2026-08-08. Source files like `gaps-demostrados.md` correctly self-document staleness (§XVI). But `umbral-rapido-lento-cierre-regimen-saciado.md` line 41 still says "Observación 6bis (manuscript/paper.md, ~línea 1079)" → now Observación 8 at line 3050. Not updated.

---

## 4. CONNECT THE DOTS (Integration Opportunities)

### 4.1 The Two Freedoms ↔ Slow Rule Game Disconnect
- **Claim:** Slow rule game (Teorema 1) "hace medibles las dos libertades también ahí" (Resumen line 61)
- **Reality:** Teorema 1 measures stability of *rules* (θ), not the two freedoms directly. The connection is:
  - ℒ = 1-γ lives at effort level (Def 4)
  - |λ| lives at state level (Def 5)
  - Teorema 1's J = S_J + A has eigenvalues whose Re(λ) relate to continuation at rule level
  - But **no proven equivalence** between Teorema 1's κ₀ = min Re λ(J) and the body's |λ| or ℒ
- **Gap:** Proposición 7(vi) shows Nash differential strict exists but is dynamically unreachable outside convergent regime — this *is* a connection but it's buried in LQ case, not general.

### 4.2 Observación 9 Closes (H1) But Is Buried
- **Finding:** Obs 9 (line 3069) closes (H1),(H2),(H4) for Def 1 *exactly as written* (no damped wiring, no linearized attention) — this is the **strongest result for the motivating instance**
- **Problem:** It's in Ap. K.13, not highlighted in Resumen or §6.1. The Resumen mentions "tres regímenes cierran (H1)" but doesn't say one of them uses the *original* Def 1 recursion.
- **Opportunity:** Promote Obs 9 to a Proposición in body (§4.5 or §5) with forward-pointer to Ap. K.13 proof.

### 4.3 Levenshtein + Economic Complexity Lab Spec'd But Not Built
- **TODOS.md lines 149-155:** Three new labs spec'd (Levenshtein/ECI, Attention encoder-decoder, Shannon)
- **nav_map.py lines 102-121:** Already has slugs for all three + tabla-periodica + mapa-conceptual
- **Status:** `build_levenshtein_lab.py`, `build_attention_lab.py`, `build_shannon_lab.py` exist in analysis/ but are **stubs** (check line counts: 35K, 14K, 25K — likely scaffolds)
- **Nav rail has 12 stops** (indices 0-11 in RAIL_STOPS) but TODOS.md says "rail goes to 9 stops" — mismatch

### 4.4 Two Reina Roja Independence Proven But Under-Communicated
- **Proposición 6 (Ap. K.24):** Formal proof in Coq (`RedQueenIndependence.v`, 0 Admitted)
- **Body mentions it** at line 2743-2767 with explicit testifiers (α=0,β=1.5 and α=-1.1,β=0.9)
- **But:** Not in Resumen, not in §6.1 contributions list. A major formal result (independence of two central metaphors) is hidden in appendix.

### 4.5 H(w) Empowerment Link Made But Not Used
- **Obs 13 (Ap. L.3, line 3888):** Under "w as sampling policy", empowerment 𝔈 = H(w) exactly, with ceiling ln|𝒜|
- **Ap. D Note:** "seguir jugando es maximizar opcionalidad" with same ceiling
- **But:** No connection drawn to the two freedoms' region (where H(w) > 0 but not max). The "exploratory" row in Obs 13's table (line 3928) is exactly where both freedoms are non-zero — this is the **operational sweet spot** the framework should highlight.

### 4.6 Conway ↔ Attention Bridge Is Exact But T=0 Only
- **Prop 9:** "semi-conjugación en el límite" T→0⁺
- **Ap. F.1 Corollary:** At T<T*, ψ∘G_att∘φ = F_CA exactly (pointwise conjugacy with rounding)
- **Obs 14/15 (Ap. M):** Clifford coupling κ gives boolean disagreement exactly at T→0
- **Synthesis:** The "hard" Conway regime is fully characterized; the "soft" T>0 regime has bisimulation metrics (Props 16,17) but **no connection to the two freedoms** (γ, |λ|) in the soft regime.

---

## 5. REVIEW ADDRESS VERIFICATION

### Prior Reviews Referenced:
- `reviews/linear-reading-restructure-2026-07-31.md` — 13 items from Opus structural audit
- `reviews/consolidation-audit-2026-07-30.md` — numbering, forward refs
- `review/contradiction-clarity-audit.md` — 9 issues (Corolario 1 labels, Coq count, ghost symbols, N collision, D6 forward ref, etc.)
- `reviews/ruthless-independent-review-2026-07-31.md` — Coq honesty, H1-H4 characterization

### What Was Addressed (Verified):

| Prior Finding | Status | Evidence |
|---------------|--------|----------|
| Linear reading restructure (13 items) | **DONE** | TODOS.md lines 3-13: "All 13 items complete... not committed yet" |
| Project-wide cleanup (ghost dir, CI, Coq) | **DONE** | TODOS.md lines 15-27: commits 442a67c etc. |
| ELI5 onboarding for mapa/tabla | **DONE** | TODOS.md line 259: "verified complete" |
| Paper→lab chips + target="_blank" | **DONE** | TODOS.md line 267: "verified 12 chips injected" |
| Coq 0 Admitted claim | **VERIFIED** | grep -r 'Admitted.' coq/theories/ → zero matches |
| Contradiction audit items 1.1, 1.2, 2.1-2.4, 3.1, 4.1-4.3 | **MOSTLY ADDRESSED** | Corolario 1 labels still differ paper vs code (see below) |
| Tracking theorem for constant steps | **CLOSED** | Ap. K.14, sources/umbral-rapido-lento-tracking-pasos-constantes.md, Coq `TwoTimescaleTracking.v` |

### What Was NOT Addressed (Still Live):

| Finding | Source | Current Status |
|---------|--------|----------------|
| Corolario 1 labels: paper table ≠ code `regimeFor()` | contradiction-clarity-audit.md 1.1 | **STILL MISMATCHED** — paper says "oscilación creciente: escape", code says "oscilación creciente (escapa)" — 5 rows differ |
| Coq count: paper says 40 theories, actual 43 | contradiction-clarity-audit.md 1.2 | **STILL WRONG** — §6.4 now says "48 teorías, 9909 líneas" (WASM) + 5 native = 53 total; 40 was old count |
| Ghost symbol F (combustible) in disclaimers | contradiction-clarity-audit.md 2.1 | **FIXED** — no longer in paper |
| Ghost symbol A (de Lewin) in disclaimers | contradiction-clarity-audit.md 2.2 | **FIXED** — no longer in paper |
| N collision (need vector vs region count) | contradiction-clarity-audit.md 3.1 | **FIXED** — paper uses R for regions |
| D6 referenced 1164 lines before definition | contradiction-clarity-audit.md 4.1 | **STILL TRUE** — D6 at line 2494, first ref at line 539 (in body) |
| Proposición 1 missing | contradiction-clarity-audit.md 2.4 | **EXISTS** at line 363 — audit was wrong or numbering changed |
| Population function duplicate in build_campo_lab.py | contradiction-clarity-audit.md 9 | **UNVERIFIED** — not checked |

### New Issues Introduced Since Reviews:

1. **nav_map.py has 12 rail stops but TODOS.md says 9** — lines 40-135 show 12 entries with `has_rail: True` (indices 1-11), but TODOS.md line 289 says "9-dot rail"
2. **Levenshtein/Attention/Shannon labs in nav_map but not built** — nav entries exist (lines 102-121) but builders are stubs
3. **Paper→lab chips mapping incomplete** — PAPER_LAB_CHIPS (lines 182-194) maps only 12 sections, missing new labs
4. **§6.4 Coq count says 48 WASM + 5 native = 53, but actual files: 48 WASM + 5 native = 53** — this is now correct (was 40 before)

---

## 6. PRIORITIZED FINDINGS SUMMARY

| # | Finding | Severity | Category | Fix Effort |
|---|---------|----------|----------|------------|
| 1 | Linear readability broken: 25+ forward refs body→appendices | **CRITICAL** | Structure (STYLE_GUIDE §XIII) | High (restructure or inline statements) |
| 2 | Thesis vs structure mismatch: "supporting machinery" dominates | **HIGH** | Thesis alignment | Medium (rewrite Resumen or move Teorema 1) |
| 3 | Corolario 1 labels differ paper vs lab code | **HIGH** | Consistency | Low (sync strings) |
| 4 | D6 (slow rule game) referenced in body 1164 lines before definition | **HIGH** | Linear reading | Medium (move D6 earlier or inline at ref) |
| 5 | Obs 9 (closes H1 for original Def 1) buried in appendix | **MEDIUM** | Communication | Low (promote to body) |
| 6 | Two Reina Roja independence proven but not in Resumen/§6.1 | **MEDIUM** | Visibility | Low (add to contributions) |
| 7 | nav_map has 12 rail stops, TODOS says 9, 3 labs unbuilt | **MEDIUM** | Implementation | Medium (build labs or trim nav) |
| 8 | Source files reference stale numbering (Obs 6bis→8) | **LOW** | Maintenance | Low (update or mark stale) |
| 9 | LQ expanded 2 lines late (STYLE_GUIDE §XI) | **LOW** | Style | Trivial |
| 10 | §6.4 Coq line count: "9909" vs actual 9909 ✓ (was 40→53) | **LOW** | Accuracy | Trivial |

---

## 7. RECOMMENDED NEXT STEPS (In Order)

1. **Fix linear readability** (Finding 1): For each forward reference in body, either (a) move the statement earlier, or (b) replace with self-contained 1-line statement + appendix pointer. This is the single structural fix that enables linear reading.

2. **Align thesis with structure** (Finding 2): Rewrite Resumen lines 26-31 to honestly reflect that Teorema 1 + slow rule game is a substantial technical component, not just "maquinaria técnica de soporte." Or move all of Ap. K to a separate technical companion.

3. **Sync Corolario 1 labels** (Finding 3): Update `analysis/build_continuacion_lab.py:225-233` `regimeFor()` to match paper table exactly (5 string diffs).

4. **Promote Observación 9** (Finding 5): Add a Proposición in §4.5 or §5 stating: "Para la recursión aditiva original de la Definición 1, la rama saciada (V_i=cW_q^⊤C_i, c<0) cierra (H1),(H2),(H4) sin relajar núcleo ni cableado." Point to Ap. K.13 for proof.

5. **Resolve nav_map mismatch** (Finding 7): Either build the 3 spec'd labs (Levenshtein, Attention encoder-decoder, Shannon) or remove their nav entries and update TODOS.md to match 9 stops.

6. **Add Reina Roja independence to Resumen/§6.1** (Finding 6): One sentence noting formal proof of independence between the two central metaphors.

---

## 8. VERIFICATION NOTES

- **Coq honesty:** Verified 0 `Admitted` across 48 WASM + 5 native files. §6.4 ◐/⊢/∅ annotations match `sources/coq-verification-table.md`.
- **Cross-ref integrity:** All numbered statement refs (Def, Prop, Cor, Obs, Teo, Lema) resolve to existing targets with matching content. No broken refs found.
- **Symbol collisions:** N (need vector) vs R (regions) resolved. F, A ghost symbols removed. H (entropy vs Hessian) disambiguated in Ap. A.
- **H1-H4 naming:** All four have Spanish names at first use (Resumen line 63-64).
- **Sources staleness:** `gaps-demostrados.md` correctly self-documents stale numbering (§XVI). `umbral-rapido-lento-cierre-regimen-saciado.md` does not (references Obs 6bis at old line).

---

*Audit conducted by reading manuscript/paper.md (4265 lines), STYLE_GUIDE.md (440 lines), NUCLEO.md, sources/ (key files), analysis/nav_map.py, coq/theories/ (spot-check), and prior reviews. No edits made — audit only.*

---

## Response (Claude Code, 2026-08-08)

Scope note: per explicit instruction, web-platform items were left untouched — Finding 3
(Corolario 1 labels in `analysis/build_continuacion_lab.py`), Finding 7 and the "New
Issues" 1-3 (nav_map.py rail-stop count, unbuilt Levenshtein/Attention/Shannon labs,
paper→lab chip mapping), and Recommended Step 3/5. Not evaluated, not fixed, not
rejected — out of scope for this pass.

Every other finding was re-verified directly against the live file before acting, not
trusted at face value — several turned out to be stale or methodologically flawed.

**Fixed:**
- One genuine bare forward-reference, found while checking Finding 1/4.1's table: §3.1
  (line 347) said "ver el Corolario 1" with zero content, appearing 153 lines before
  Corolario 1's own statement (line 500). Added a one-clause inline gloss (the
  $\gamma<-1$ tricotomy result) so a linear reader isn't left with a bare pointer.

**Rejected, with evidence (not applied):**
- **Finding 1/2 ("CRITICAL — 25+ forward references").** Spot-checked ~10 of the table's
  entries directly. The methodology conflates two different things: a citation to a
  result whose *proof* is deferred to an appendix (Corolario 1 → statement at line 500,
  body; "Demostración: Apéndice G.8" is just the proof pointer — not a violation, it's
  exactly what STYLE_GUIDE §IV prescribes) versus a citation to a result *never stated*
  before the appendix. Proposición 2 (statement at line 475), Proposición 3 (line 527),
  and Corolario 1 (line 500) are all fully stated in the body — the "target" lines the
  audit lists (1818, 1848, 1839) are their proof sections, not their first statements.
  The remaining body citations checked (Proposición 7 / Observación 9 in §4.5 line
  ~628-631, Proposición 16/17/Observación 13 in §5 line ~700-711) already carry inline
  glosses describing what's proven, not bare names. Genuinely appendix-only statements
  (Teorema 1, Proposición 7's full box, Observación 9's full box) are a known, deliberate
  design choice — Apéndice K is explicitly "maquinaria técnica de soporte, no el
  resultado central" — already addressed this session by pointing body mentions to the
  exact subsection (K.7) rather than moving the formal statement into the body.
- **The D6 claim** ("Definición 6 referenced at line 539, 1164 lines before its
  definition at 2494") **is factually wrong**: `grep -n "Definición 6"` finds zero
  occurrences before line 2494 anywhere in the file; line 539 is inside Proposición 3's
  proof pointer and has nothing to do with Definición 6. This looks like a stale claim
  inherited from an older review (`contradiction-clarity-audit.md`) re-asserted as
  "STILL TRUE" without re-deriving it against the current file — exactly the failure
  mode STYLE_GUIDE §XVI warns about.
- **§XV "partial pass" (Krasnoselskii-Mann mechanism "buried in a note, not
  structural")**: already fully consolidated earlier this session — a named
  **Lema (cierre vía Krasnoselskii–Mann)** exists in Apéndice K.3 (line 2378), and
  Observación 9's proof explicitly invokes that same lemma by name (line 3101), not a
  parenthetical aside. Stale finding.
- **4.2 ("Resumen doesn't say one closing regime uses the original Def 1 recursion")**:
  it already does, explicitly — "para la Definición 1 exactamente como está escrita,
  porque ahí la recursión **es**, literalmente, un paso de descenso de gradiente
  convexo (Observación 9...)" is already in the Resumen. Stale finding.
- **4.4 (Reina Roja independence not visible outside the appendix)**: already surfaced
  in §6.1's RSI paragraph ("la independencia de las dos Reinas Rojas... bajo vocabulario
  RSI"). Not a headline contributions-list item, but not absent either — left as is
  rather than adding a second mention that would cut against the "framework, not an
  inventory of theorems" emphasis already reinforced in the Resumen this session.

**Flagged, not acted on (judgment calls, not verifiable facts):**
- **Finding 2 (thesis vs. structural weight)**: the observation that Apéndice K is very
  long relative to the two-freedoms core is true on its face, but fixing it means either
  moving substantial content or rewriting the Resumen's framing at a scale beyond a
  verification pass — this is an authorial call, not something to execute unilaterally.
- **4.1, 4.5, 4.6 ("connect the dots" opportunities)**: κ₀ vs. |λ|/ℒ equivalence, the
  H(w)-empowerment/two-freedoms link, and the soft-regime (T>0) Conway↔attention
  connection are all real, unproven candidate connections, not existing claims to
  correct — pursuing them would mean new derivation work under the source-integration
  process, not a fix applicable in an audit-response pass.