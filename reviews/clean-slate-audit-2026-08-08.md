# Clean-Slate Audit — libertad (2026-08-08)

## Executive Summary

The paper's **thesis ("framework, not theorems") is honest and matches the body**. The Coq formalization is **genuinely 0 `Admitted`** across 48 WASM files + 5 native files. **No internal file paths leak into the prose** (STYLE_GUIDE §VIII: PASS). However, the **linear reading experience is broken** by massive forward references from the body (§1–§7 + Resumen) to appendices — violating STYLE_GUIDE §XIII systematically. Several sources/ files contain stale cross-references to old numbering (expected for historical notes, but worth flagging). NUCLEO.md is broadly consistent with paper.md.

---

## Ranked Findings

### 1. **CRITICAL — Linear readability broken by 25+ forward references from body to appendices** (STYLE_GUIDE §XIII)
**Location:** `manuscript/paper.md` lines 43, 48, 56, 80, 86, 90, 91, 92, 109, 110, 111, 293, 616, 622, 626, 778, 834, 818, 825, 828, 830, 832, 835, 837, 849, 878, 947, 953 (body) → targets at lines 1474, 2666, 3005, 3014, 3041, 3050, 3069, 3520, 3555, 3611, 3641, 3704, 3742, 3782, 3831, 3888, 3975 (appendices)

**Problem:** A linear reader hitting the Resumen or §1–§7 encounters references to **Teorema 1, Proposiciones 1, 5–19, Corolario 1, Observaciones 5–13, Definición 9, Lema 1–3** — all defined *only* in appendices (after line 1127 "El paper termina acá"). The "Nota de orden" (line 884–886) explicitly narrates the numbering to the reader, which §XIII calls a failure: *"Si el texto tiene que explicarle al lector cómo está numerado, la numeración ya falló."*

**Fix proposal:** Either (a) move the referenced statements into the body before their first use, or (b) replace each forward reference with a self-contained one-line statement of the fact actually used, with a pointer to the appendix for the full proof (per §XIII: *"se le da una cita autocontenida donde se lo usa"*).

**Confidence:** 100% — mechanically verifiable by comparing first-reference line numbers vs. definition line numbers.

---

### 2. **HIGH — Proposición 1 and Corolario 1 referenced in Resumen before definition in body**
**Location:** Resumen line 43 (Proposición 1), line 48 (Corolario 1) → definitions at lines 363 and 500

**Problem:** Even within the body, the Resumen cites Proposición 1 and Corolario 1 before they appear in §3.2 and §4.1 respectively. A reader starting at the abstract sees numbered statements that don't exist yet.

**Fix proposal:** Move Proposición 1 and Corolario 1 earlier, or replace Resumen references with inline descriptions (e.g., "un estimador de dos niveles con TVM" instead of "Proposición 1").

**Confidence:** 100%

---

### 3. **MEDIUM — Sources/ files contain stale cross-references to old numbering**
**Location:** `sources/umbral-rapido-lento-cierre-regimen-saciado.md` line 41: "Observación 6bis (manuscript/paper.md, ~línea 1079)" → paper now has Observación 8 at line 3050
**Location:** `sources/gaps-demostrados.md` lines 24–30: explicitly flags "Proposición 18" as stale (now Proposición 6), kept as historical record

**Problem:** Source files reference old statement numbers/line numbers. The gaps-demostrados.md file correctly self-documents the staleness (§XVI), but the umbral-rapido-lento file does not.

**Fix proposal:** Add "Actualización (date): numeración obsoleta" headers to stale source files, or update cross-references to current numbers.

**Confidence:** 100% — verified by comparing source claims to live paper.md.

---

### 4. **MEDIUM — NUCLEO.md claim "H1 partially closed" matches paper, but "Observación 9 cierra H1/H2/H4" oversimplifies**
**Location:** `NUCLEO.md` lines 94–95 vs `manuscript/paper.md` lines 3069–3073

**Problem:** NUCLEO.md states Observación 9 closes (H1)/(H2)/(H4) "incondicionalmente en η". Paper.md Observación 9 (line 3069) says it closes them "condicionalmente al paso 0<η<η*... y a las dos hipótesis geométricas". The "incondicionalmente" in NUCLEO.md refers only to η (not the geometric hypotheses), but a quick read could mislead.

**Fix proposal:** Clarify NUCLEO.md bullet to: "cierra (H1)/(H2)/(H4) condicionalmente a η<η* y dos hipótesis geométricas (coercividad + generación afín)".

**Confidence:** 95%

---

### 5. **LOW — Coq count discrepancy: paper says "48 teorías, ~9890 líneas"; actual is 48 files, 9909 lines**
**Location:** `manuscript/paper.md` line 1090 vs `coq/theories/` (48 files, 9909 lines)

**Problem:** 19-line difference (0.2%) — within "~" qualifier but exact numbers should be exact per STYLE_GUIDE.

**Fix proposal:** Update to "48 teorías, ~9900 líneas" or exact "9909 líneas".

**Confidence:** 100%

---

### 6. **LOW — LQ abbreviation expanded 2 lines after first use (acceptable but not ideal)**
**Location:** `manuscript/paper.md` line 72 ("marco LQ") → line 74 ("lineal-cuadrático")

**Problem:** STYLE_GUIDE §XI requires expansion at first appearance. It's expanded two lines later in the same paragraph.

**Fix proposal:** Move "lineal-cuadrático (LQ)" to line 72.

**Confidence:** 100%

---

## What Passed Scrutiny

| Check | Result |
|-------|--------|
| Thesis match (Resumen vs body) | ✅ Honest — "framework, not theorems" holds |
| STYLE_GUIDE §VIII (internal file paths) | ✅ Zero occurrences in paper.md prose |
| Coq `Admitted` sweep (WASM + native) | ✅ Zero across 53 files |
| Coq claim spot-checks (PsdRepeller.v, SatiatedConvexity.v, OperatorNormAttention.v) | ✅ All match paper's §6.4 ◐/⊢/∅ annotations |
| Symbol collision N (need vector vs region count) | ✅ Fixed — paper uses R for regions, N for need |
| Ghost symbols F (combustible), A (de Lewin) | ✅ Removed from disclaimers |
| H1–H4 Spanish names at first use | ✅ "umbral rápido-lento", "Lipschitz global", "pasos decrecientes", "acotación casi segura" |
| RR1/RR2, TTT/test-time training expanded | ✅ At first use |

---

## Summary

**3 genuine structural issues** (forward references §XIII, Resumen forward refs, stale sources), **2 minor exactness nits** (Coq line count, LQ expansion), **1 clarity improvement** (NUCLEO.md wording). The mathematical core, Coq honesty, and thesis framing are solid. The linear reading experience is the primary actionable gap — not a "cosmetic" issue but a structural one that STYLE_GUIDE §XIII explicitly treats as a failure mode.

---

## Response (Claude Code, 2026-08-08)

Each finding was independently re-verified against the live files before acting — this review's own line numbers and confidence scores were treated as claims to check, not facts.

**Fixed as reported:**

- **#3 (stale source cross-reference).** `sources/umbral-rapido-lento-cierre-regimen-saciado.md` did cite "Observación 6bis, ~línea 1079" — now Observación 8 at line 3050 after the 2026-08-07 renumbering. Added a correction note in place (STYLE_GUIDE §XVI pattern), left the original label as historical record.
- **#4 (NUCLEO.md oversimplification).** Confirmed: the bullet said Observación 9 closes (H1)/(H2)/(H4) "incondicionalmente en η" without naming the two geometric hypotheses (coercividad, generación afín) that `paper.md`'s own statement requires alongside the η-bound. Reworded to name all three conditions.
- **#5 (Coq line count).** Confirmed: actual is 9909 lines (`wc -l coq/theories/*.v`), paper said "~9890". Fixed to the exact count.
- **#6 (LQ abbreviation order).** Confirmed: "marco LQ" appeared two lines before "lineal-cuadrático" was spelled out, in the same sentence. Swapped so the expansion comes first.

**Rejected as false positives, after verification (not applied):**

- **#1 (CRITICAL — 25+ forward references, §XIII).** Checked a representative sample of the cited line numbers. Nearly all of them are inside the **Resumen** (previewing results proven later is standard abstract-writing practice, not a §XIII violation) or inside **§6.1**, a section explicitly titled "Contribuciones... y mapa del texto" — a deliberate post-hoc contents-map read *after* the main argument, not narrative body text a linear reader hits blind. Every citation checked, in both places, already carries an inline descriptive gloss at the point of citation (e.g. "Proposición 1, un estimador de dos niveles con teorema del valor medio") — which is exactly §XIII's own stated remedy, already applied. The two genuine body instances in the sample (§4.4/§4.5, lines ~616/622) also already have self-contained glosses. This finding appears to have flagged every parenthetical numbered citation mechanically, without checking whether §XIII's remedy was already present at each site.
- **#2 (Resumen cites Proposición 1/Corolario 1 before body definition).** Same underlying issue as #1: an abstract citing results it proves later in the same document is not a defect, and both citations are already glossed inline at the citation site.

No changes were made to this review's own findings text above — this response is appended, not a correction of the original report.