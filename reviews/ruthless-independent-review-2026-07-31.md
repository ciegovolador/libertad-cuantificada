# Ruthless independent review — 2026-07-31 (Opus, fresh read)

Read-only. Full sliding-window read of `manuscript/paper.md` (3501 lines), body §1–§7 then
appendices A,B,C,D,E,F,G,H,I,K,L,M, plus `STYLE_GUIDE.md` in full. Every inline citation of a
numbered statement was checked at **both ends** (target exists at that number **and** the citing
sentence's math matches the target). Prior review files were consulted only **after** this pass, to
separate new findings from overlap.

Bottom line: the structural renumber (headers + Apéndice G) is complete and correct. All 22
`G.n` pointers resolve to the right statement; Definición 1–11, Observación 1–12, Proposición 1–17,
Lema 1–3, Corolario 1–5, Teorema 1 all present with no gaps or duplicates; no `Apéndice J`, no stray
statement-level `bis/ter`. The surviving defects are **inciso-level cross-reference drift** — the same
class both prior audits named — that leaked through in spots the earlier passes did not touch.

---

## Major — wrong pointers that misdirect the reader (all NEW; renumbering drift)

The LQ proposition is **Proposición 7** in the current scheme. In a *prior* scheme it was Prop 8; the
`8→7` fix was applied nearly everywhere (e.g. Apéndice K line 2765 now correctly reads `7(iv)`), but it
**survived in two places**. Prop 8 ("test de dos niveles para la sensibilidad de reglas") has **no
incisos**, so any `Proposición 8(i–v)` is definitionally wrong.

**M1 — line 2310 (Apéndice H.1).**
> "en el filo exacto de la Proposición 7 ($\mathrm{tr}\,S_J=0$, $\det J=2/\Delta_{\text{fast}}>0$ **por 8(iv)**)"
`det J = 2/Δ_fast` is **Proposición 7(ii)** (line 873); `tr S_J = 0` at the threshold is **7(v)**.
Fix: `por 7(ii)` (or `7(ii)/7(v)`). `8(iv)` points at a proposition that has no inciso (iv).

**M2 — line 2923 (Proposición 11, "Verificación LQ").**
> "dando $2/\Delta_{\text{fast}}=\det J$: coincide exactamente con la **Proposición 8(ii)**."
Same bug: `det J = 2/Δ_fast` is **Proposición 7(ii)**. Fix: `Proposición 7(ii)`.

**M3 — line 2367 (Apéndice H.6).**
> "el patrón '$m=2$ dócil, $m\ge3$ salvaje' que la **Proposición 12/16** rederiva vía Poincaré–Bendixson"
**Proposición 16** is "simetría de $\kappa$" (Apéndice M.2) — nothing to do with the $m=2/m\ge3$
threshold. The two results that establish it are **Prop 12** (P–B, chaos impossible at $m=2$) and
**Prop 13** ($m=3$ refutation). Fix: `Proposición 12/13`.

**M4 — line 1505 (Apéndice A, symbol table).**
> "$B_{\text{game}}$ | bivector del Jacobiano del juego $B_A$ (Apéndice L, **Cor. 2**)"
$B_A$ is defined in **Corolario 3** (line 2842); the same table's row for `ι, B_A` (line 1501) correctly
says "Corolario 3". Corolario 2 is the body's LQ scale-coupling result (§4.5.6) — unrelated. A reader
chasing $B_{\text{game}}$ lands on the wrong corollary. Fix: `Cor. 3`.

---

## Minor

**m1 — line 1427 (§6.3 reading map).**
> "**G** — las demostraciones del cuerpo, y de los dos resultados **de D y F** que las necesitan (Lema 2, Proposición 9)"
**Lema 2** is stated in **Apéndice E** (line 1782, "acotado implica eventualmente periódico"), not D.
Proposición 9 is in F. Fix: `de E y F`.

**m2 — line 1126 (§4.5.11).**
> "un caso lateral que la Proposición 12 declara explícitamente sin cubrir (**Apéndice L, arriba** —la Proposición 12 se prueba a sí misma, sin pointer a G)."
Apéndice L is **below** §4.5.11 (line 2778 vs 1118); "arriba" is directionally wrong — should be
"más adelante" / "Apéndice L". (This sentence is the rewrite of the old `(G.9)` pointer bug flagged in
CONTRADICTION_AUDIT G-2; the `(G.9)` is gone, but the rewrite introduced this directional error.) The
tail "se prueba a sí misma, sin pointer a G" also narrates the numbering scheme to the reader (§XIII).

**m3 — Apéndice K is orphaned.** The only occurrence of "Apéndice K" in the file is its own header
(line 2761). Nothing in the body or §5 points to it: §4.5.11 discusses "el filo de Hopf", §5 item 1(c)
prescribes "variedad central + coeficiente de Lyapunov (Kuznetsov, 2004)", and the glosario (line 2731)
says the Hopf calc is "declarado como abierto en vez de desarrollarlo (§4.3, §5 ítem 1(c))" — yet
Apéndice K is exactly where that normal-form procedure is spelled out. It is reachable only via the
reading-map list (line 1435). Add an inline `(Apéndice K)` at §4.5.11 and/or §5 item 1(c).

---

## Style / low

**s1 — Apéndice G intro claim "en el orden en que aparece" (line 2041) is inaccurate.** Every `G.n`
pointer resolves, but the appendix is **not** in body reading order, and the title "Demostraciones
(§2–§4)" undersells its scope:
- **G.2 / G.3** prove Observación 7 / 8, which live in **Apéndice C** (not §2–§4), yet sit before
  **G.4** (Observación 2, §3.2).
- **G.7** (Observación 3, §4.5.1) precedes **G.8** (Corolario 1, §4.2).
- **G.21** (Proposición 6, §4.5.5) sits after **G.14** (Proposición 7, §4.5.6) — Prop 6 appears in
  reading order right after Prop 5, but its proof is second-to-last.
Reader-invisible (pointers resolve), but the prose claim is false and it is the "insert-where-convenient"
residue §XIII warns about, at the level of Apéndice G's own numbering.

---

## Confirmed still-open (overlap with CONTRADICTION_AUDIT_2026-07-31, not new)

- **Y-2 (line 857–858).** Dangling parenthetical `> (el próximo estado propio bajo la regla propia):`
  sits between the notation box and the energy display; `x_P^{+}`/`x_E^{+}` are **used** at 858 but only
  defined later (line 2200, inside the proof). The one genuine definition-before-use in the linear read.
- **M-6 (line 1898).** `φ (recta, distinta de la regla φ)` — "recta" is confusing (the map is not
  linear); it is disambiguating the glyphs `φ` vs `varphi`. Still present.
- **§6.4 (line 1447–1449).** The ⊢ list now reads `… Obs. 1, 7, 8, … Obs. 5, 6` — Obs 5 was restored
  since tier4 Finding 1, but **Obs. 8** is still listed as Coq-⊢, which tier4 flagged as unsupported by
  `sources/coq-verification-table.md`. Reconcile against that table.
- **R-1 megaparagraphs.** H.12 (line 2622, ~3300 chars), H.15 (line 2636), plus 2632/2634/2638 — single
  unwrapped sentences that defeat `git diff`. Content fine; wrap at sentence boundaries.

---

## Verdict

**(a) New vs. overlap.** 8 new issues (4 Major M1–M4, 3 Minor m1–m3, 1 Style s1) + 4 confirmed-still-open
overlaps. The four Major bugs are genuinely new: both prior audits caught *sibling* instances of the same
`8→7` drift and the `(G.9)` pointer, and those were fixed — M1–M4 are the ones that slipped past. Every
Major is a cross-reference, which is exactly the "recurring defect class" CONTRADICTION_AUDIT named.

**(b) Linear flow.** Yes, the document reads as one front-to-back flow. Forward references in §4.5.8 to
Apéndice L (Prop 10/12) each carry an honest self-contained inline gloss (§XIII-compliant). The only true
definition-before-use is `x_P^{+}/x_E^{+}` at line 858 (overlap Y-2). Capa 0 / Capa 1 anchors are present.

**(c) Confidence the renumber is complete/correct.** High for structure (headers, Apéndice G, body
cross-refs at the statement level — all verified). Moderate for **inciso-level** citations: `Prop N(x)`
references are where drift keeps leaking (M1, M2, M3), and the symbol-table pointer (M4). None change a
mathematical claim — each still points *near* the right place — but each sends a careful reader to the
wrong numbered target. Recommend one dedicated pass grepping every `Proposici[oó]n \d+\(` against the
current inciso structure before considering the renumber closed.
