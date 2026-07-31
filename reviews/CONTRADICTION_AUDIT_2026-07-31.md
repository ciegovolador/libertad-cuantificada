# Contradiction & Definition-Before-Use Audit (third pass)

**Date:** 2026-07-31
**Paper lines:** 3505
**Method:** Fresh full direct read — body 1–1200 and appendices/back matter 1351–3505
(segments 1200–1350 covered in the previous pass), plus target re-reads of every claim
cited below. All line numbers verified against the current working tree
(`git diff` vs HEAD `a444dd0` shows the file already carries 421 insertions/373
deletions of uncommitted fixes). The subagent tri-split attempt produced empty results;
this pass is the direct read.

---

## Part A — Disposition of the 2026-07-30 audit (14 items)

| # | Item | Status |
|---|---|---|
| 1 | H.7 period/frequency inversion | **FIXED.** Lines 2380, 2392–2393 now read correctly: período `2π√(Δ_fast/2)`; frecuencia diverge como `(1−ρ²)^{−1/2}`, período se achica como `(1−ρ²)^{1/2}`. |
| 2 | `R_E²` used undefined (line 993) | **FIXED.** Line 999 defines `R_E := max_i ‖e_i‖` inline before first use at 1008. |
| 3 | `G` used before definition (1012 vs 1031) | **FIXED.** Observación 4 (line 1016–1018) now defines `G` inline: "la matriz apilada de bloques… Proposición 12, Apéndice L". |
| 4 | §4.5.10 table "(H1) Abierta" vs Observación 9 falsity | **FIXED.** Line 1080: "**Abierta en general**; resuelta y falsa para R=2 (Observación 5, abajo)". |
| 5 | Lema 2 cited for "contracción local en θ" | **PARTIALLY FIXED.** Citation now points to Proposición 4 (correct), but the phrase "contracción local **en θ**" persists → new finding **Y-1**. |
| 6 | Resumen vs §4.5 Alcance regime naming | **FIXED.** Line 22 and line 577 both say "núcleo linealizado (§4.5.7)". |
| 7 | `μ'/λ'` ratio asserted as coupling, underived | **NOT FIXED.** Line 348 still reads "μ'/λ': la cultura moldea la subjetividad"; §2.2 nota (line 213) does declare the relation "no se deriva aquí". → new **M-2**. |
| 8 | `Λ = 0` in Resumen without caveats | **NOT FIXED.** Line 100 still unconditional; caveats live in §4.3/§4.4/Apéndice B. → new **M-3**. |
| 9 | §5 item 1(c) omits Poincaré–Bendixson isolated-equilibria caveat | **ADDRESSED.** Caveat now written into §4.5.11 (lines 1127–1130), immediately before §5 — but the new pointer "(G.9)" is wrong → new **G-2**. |
| 10 | "sin remedio" (§5 item 9) | **NOT FIXED.** Retained; defensible — the item explicitly frames SGA as "ya tiene maquinaria externa, no explotada". → new **M-4** (suggestion only). |
| 11 | Proposición 5 "semi-conjugación" vs "conjugación exacta" | **RESOLVED in substance.** §6.1 item 6 (line 1307–1310) now scopes the exactness to Proposición 14's `T⋆` threshold, consistent with Prop 14(iii) "semi-conjugación puntual" (line 3111). |
| 12 | Duplicate notation tables (Appendix A ≈ "J") | **RESOLVED.** No Appendix J exists; single consolidated table in Appendix A. |
| 13 | `H.9'` prime suffix | **PARTIALLY ADDRESSED.** Line 2468 now discloses "(etiqueta de lema, no una subsección nueva)". Stylistic residue only. |
| 14 | Forward reference to H.15 from Appendix C | Acceptable (structural; pointer is correct). |

Net: 8 fully fixed/resolved, 1 addressed (new pointer bug), 2 residual-as-minor, 1 deliberate.

---

## Part B — New findings

### GREEN (mechanical, zero-risk edits)

#### G-1. Leftover `D` in the G.12 proof (should be `Δ_fast`)

**Line 2218** (Apéndice G.12, Corolario 5 proof):

> "si $\alpha_{\text{fast}}\beta_{\text{fast}}<0$, $\rho^2=-\alpha_{\text{fast}}\beta_{\text{fast}}$ y **$D=1+\rho^2$**; en ambos casos $\Delta_{\text{fast}}=1-\mathrm{sgn}(\alpha_{\text{fast}}\beta_{\text{fast}})\rho^2$."

The symbol is `Δ_fast` since the rename; `D` survives only here. Should read `Δ_fast = 1+ρ²`. Grep confirms this is the sole `D=` survivor in the file.

#### G-2. Wrong pointer "(G.9)" for the Poincaré–Bendixson caveat

**Line 1130** (§4.5.11):

> "la tricotomía de Poincaré–Bendixson (Proposición 15) exige equilibrios **aislados**… un caso lateral que la Proposición 15 declara explícitamente sin cubrir **(G.9)**."

G.9 is the proof of Teorema 1. The caveat lives in Proposición 15 (Apéndice L). Should be "(Proposición 15, Apéndice L)".

#### G-3. "Proposición 8(v)" should be "8(iv)" (Apéndice K)

**Line 2769**:

> "Hopf **supercrítico** — emerge un **ciclo límite atractor** (órbitas cerradas estables, como en la **Proposición 8(v)** en $\beta_{\text{fast}}-\alpha_{\text{fast}}=2$)."

The closed-cycle result at β−α=2 is **8(iv)**; 8(v) is the S_J/A decomposition. Corroborated by the paper's own citation at line 2219 ("Proposición 8(iv)"). Same line also calls Prop 8's cycle "estables" — Prop 8's own note calls it "ciclo neutro, no atractor" (Lyapunov-stable, not asymptotically); if the comparison to supercritical Hopf (attractor) is kept, add "—neutras" or "estables en el sentido de Lyapunov".

#### G-4. "Apéndice H" pointer for Hopfield/Ramsauer should be "C"

**Line 1010** (§4.5.7bis):

> "sin necesitar $W_v=W_k$ (a diferencia de la vía de reemplazo puro de Hopfield/Ramsauer, **Apéndice H**)."

The Hopfield/Ramsauer equivalence (modern Hopfield / diffusion denoiser) is in **Apéndice C** (lines 1613–1663, incl. the tied-reading `Cov_w(V,C)=Var_w(V)` note at 1660). No Hopfield/Ramsauer discussion exists in Apéndice H (grep: occurrences only at 1613, 1614, 3472).

#### G-5. "tras la Definición 8" is the wrong location pointer

**Line 1072** (§4.5.9):

> "el alcance condicional del Teorema 1 ya está declarado arriba, **tras la Definición 8**."

The "Alcance del Teorema 1" box is at lines 574–582 — *before* Definiciones 6 (586), 7 (714), 8 (800). Should be "arriba, en la apertura de §4.5".

### YELLOW (notation / wording, low risk)

#### Y-1. "contracción local en θ" — should be "en x"

**Line 1080** (verification table, row H1):

> "El mapa $F(x;\theta)$ con *softmax* es una contracción local **en θ** (Proposición 4)… La contracción local de la Proposición 4 no implica globalidad."

Proposición 4 proves local contraction in the **state** x, not in the rules θ. Residual of the partial fix of prior item 5.

#### Y-2. Dangling fragment in the Proposición 8 statement; `x_P^+`/`x_E^+` used before definition

**Line 861**: a lone parenthetical sits between the notation box (line 860) and the energy display (862):

> "> (el próximo estado propio bajo la regla propia):"

`x_P^+`/`x_E^+` are used in ℱ_P/ℱ_E at 862–863 but only defined later (line 904: "$x_P^+ = x_P^*(\theta)$", inside the proof; line 2203). Fold the fragment into the notation box and define the `+` superscript there (e.g. "el próximo estado propio $x_i^+ := \ldots$ bajo la regla propia").

### MINOR (wording / caveat scope)

#### M-1. H.7 falsable prediction not scoped to the αβ>0 branch

**Lines 2389–2394**: "la frecuencia del ciclo lento debería **divergir** como $(1-\rho^2)^{-1/2}$" is stated unconditionally. Corolario 5's identity `ω²(1−sgn(αβ)ρ²)=2` (line 2220) makes this true only in the αβ>0 branch; in the αβ<0 branch (β−α=2, α<0) ω→1 as ρ→1 — no divergence, period→2π. Scope the prediction ("en la rama αβ>0…").

#### M-2. `μ'/λ'` cell asserted without derivation

**Line 348** (Tabla de notación, fila Percepción): "μ'/λ': la cultura moldea la subjetividad (memes como priors; Dawkins, 1976)". The §2.2 nota mitigates; optionally mark the cell "declarado, no derivado (nota §2.2)".

#### M-3. `Λ = 0` in Resumen without inline caveat

**Line 100**: "y $\Lambda = 0$ (exponente de Lyapunov) en el régimen no lineal". Caveats (Λ=ln ρ(J) only at a hyperbolic fixed point) live in §4.3/§4.4/Apéndice B. Acceptable as a teaser; note only.

#### M-4. "diagnosticado aquí sin remedio" vs Appendix H's remedies

**Line 1232** (§5 item 9): "rotacional $A\neq0$ diagnosticado aquí sin remedio". Intentional (item frames SGA as external machinery "no explotada"), but the phrase sits at reading distance from H.1/H.2 (LOLA, Dirac-GAN) which *do* give regulators. Optional: one cross-ref to those lines.

#### M-5. "banda central (§4.4)" — §4.4 never uses the term

**Line 1719** (Apéndice D). "Banda central" is coined in Apéndices C/D/E.1 (occurrences: 1704, 1719, 1776, 1874); §4.4 speaks of "el filo |λ|=1". Reference "el filo espectral (§4.4)" or introduce the term in §4.4.

#### M-6. "φ (recta, distinta de la regla φ)" — unclear qualifier

**Line 1901** (Apéndice F.2): "con $\phi$ (recta, distinta de la regla $\varphi$) la codificación configuración → embeddings". The map `F_CA = lim G_att∘φ` is not linear, so "recta" cannot mean that; the parenthetical is presumably disambiguating the glyphs φ vs φ (varphi). Reformulate (e.g. "φ (escrito recto)… frente a la regla φ en cursiva").

### READABILITY (source format)

#### R-1. Six megaparagraphs (single-line >900 chars)

Lines 1010 (1222 ch), 2626 (3342 ch), 2632 (1084), 2634 (1235), 2638 (1253), 2640 (2257). H.12 and H.15 are unwrapped walls of text; they read as one paragraph each and defeat `git diff`-able editing. Recommend wrapping at sentence boundaries — content untouched.

---

## Summary

- **Prior audit (14 items):** 8 fully fixed, 1 addressed-with-new-bug (→ G-2), 2 folded into new minors (M-2, M-3), 1 deliberate (M-4), 1 stylistic residue, 1 structural.
- **This pass:** no Critical, no new content-level contradictions. 5 green mechanical fixes, 2 yellow, 6 minor, 1 formatting note.
- **Pattern worth watching:** internal cross-references are the recurring defect class (G-2, G-3, G-4, G-5) — all four are pointers that drifted or were mis-numbered during the recent section renumbering.
