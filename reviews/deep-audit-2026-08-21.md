# Deep audit — 2026-08-21

> **NOTE (2026-08-21, later): a fix round was applied concurrently while this
> audit ran.** Part I/II line numbers refer to the pre-fix tree (HEAD `7116c97`,
> paper.md 4449 lines); the working tree was edited during the session (paper.md
> now 4460 lines, global renumbering of results). **Part IV below re-verifies
> every finding against the post-fix tree and classifies each item.**

Full-project audit: repo hygiene, web/Coq chain, build/test wiring, and a
**mathematical coherence & consistency pass** over `manuscript/paper.md`
(fundamentals §2–§4, Apéndices A/B/E/F/K/L/M) with hand recomputation of the
load-bearing identities. Method: parallel subagent audits per area + direct
verification of every HIGH finding against the raw files. Nothing was edited;
this document is the deliverable.

---

## Part I — Repo level

### Commit-or-lose (do first)

1. **`sources/SNAPSHOT-2026-08-09-session-handoff.md` is untracked**, yet
   TODOS.md:5 says "read that file first, it has everything." A fresh clone or
   `git clean -fd` loses the sole record of that handoff. Commit it.
2. **21 modified files uncommitted** (+273/−83): `.github/workflows/ci.yml`,
   `.gitignore` (Coq tactic caches), `TourEngine.js` resync,
   `artifacts/web/embed/index.html` bugfixes, ~15 `sources/*.md`. The ci.yml
   comment block documents test fixes whose code landed in `cfeff8e` while the
   workflow edit itself is still local — origin/main's CI does not match the
   tested configuration. Commit as a coherent set (backport embed fixes into
   `build_embed.py` first, see I.6).

### Broken connections

3. **Glossary link 404s site-wide.** Glossary moved Apéndice K→I, but six
   source locations still emit `paper.html#apéndice-k-glosario-de-términos-externos`:
   root cause `analysis/template_base.py:274,382`, plus overrides
   `build_campo_lab.py:267`, `build_attention_lab.py:235`,
   `build_levenshtein_lab.py:683`, `build_living_paper.py:110`. All 12 rail
   pages affected.
4. **`artifacts/web/paper.html` stale by two paper revisions** (built ~Aug 10;
   paper revised Aug 18 `95c8bad` and Aug 21 `7116c97`). No Proposición 20 on
   the site.
5. **`embed/index.html` hand-patched outside its builder**: service-worker
   registration, pointer-coarse tap-target CSS, per-lab tour dispatch exist
   only in the artifact (`analysis/build_embed.py:206-268` lacks all three).
   Regenerating silently drops them.
6. **Coq browser bundle covers 21/62 theories.** Recent general-dim chain
   pieces `GronwallExponentialDecay.v`, `BendixsonGeneralDim.v` are
   self-contained and trivially addable to `build_coq_web.py` ALL_THEORIES;
   builder docstring stale ("8 self-contained"), dead `LinearAttention.v`
   dep entry.
7. **JS test layer orphaned.** `jest.config.js` + 6 JS test files are wired to
   nothing: no root package.json, `run_tests.sh` runs 3 pytest suites only, CI
   runs pytest only. Duplicate pairs exist (`embed-builder.test.js/.mjs`,
   `sync-client.test.js/.mjs`). Wire into CI or delete.

### Documentation truthfulness rot

8. **AGENTS.md:75** — "WASM bundle is pre-built and committed" is false:
   `artifacts/web/coq/` has zero tracked files (gitignored). Reword to
   "regenerable via ./analysis/build_all.sh".
9. **README.md:98,112,121** — claims "diez teorías"; actual count is 62 `.v`
   files (+5 native). Three occurrences. Dead links at :131,138–140
   (`reviews/COQ_COVERAGE.md` → `reviews/architecture/…`, etc.).
10. **TODOS.md:24–34** — "DONE, not committed" entry is stale; dozens of paper
    commits landed since 2026-07-31. The "next step is a commit decision"
    instruction will misdirect the next session.
11. **nav_map.py:16–17** header comment says tabla/mapa rail is TODO; both have
    `has_rail: True`.
12. **STYLE_GUIDE.md itself has scrambled sentences** (:42–43, :97, :149–154,
    :362–370) — the rulebook needs its own repair pass.

### Cruft / sprawl

13. `review/` (untracked, one file) vs `reviews/` — merge into
    `reviews/contradiction-audit-2026-07-29.md`, delete the directory.
14. `manuscript/` holds 4 process files (`review-nonsense.md`,
    `review-ruthless{,-2}.md`, `plan-fix.md`) — distinct docs, not duplicates
    of anything in `reviews/`, but they belong there archived; manuscript
    should be source-only.
15. Root junk: tracked one-off `fix_builders.py` vs gitignored siblings
    (`find_theme.py`, `fix_meta_lab.py`, `update_theme.py`) still on disk —
    pick a policy both ways. `PLAN_ENG_REVIEW.md` frozen Jul-13 snapshot
    ("13 scripts, 11 pages"; reality 33/14) — archive or delete.
16. `graphify-out/`: top-level graph.json current (Aug 20) ✓; thirteen dated
    snapshot subdirs (~27 MB) can be pruned to the last 1–2. AGENTS.md should
    note graphify-out/ is gitignored/machine-local.

### Missing tasks (open threads nobody owns)

17. ac-lab "optionalidad" caption decision (TODOS.md:138–143) — known-disproved
    framing, pending since July.
18. J.11 Orban thread blocked on reading arXiv:2606.00235 in full; J.12
    candidate ($R_0$/next-generation operator) noted, not started.
19. `test_lab_bdd.py` dependency decision (Python playwright) — documented in
    ci.yml comments, absent from TODOS.md.
20. No automated guard exists for the E.3 census numbers or tabla↔paper marks
    (`tests/test_coq_table_drift.py` scope excludes semantic status by design,
    docstring :17–21).

---

## Part II — Math coherence & consistency

### HIGH

**M1. K.14 corollary overreach — finite-horizon bound used for an
infinite-horizon claim** (`paper.md:3363–3371`). The tracking bound carries
`C(T)=e^{L_ḡT}`, growing exponentially in the horizon; it is then used via
Benaïm Thm 5.7 to conclude accumulation points of `{θ_k}` lie in the internally
chain-transitive set — an infinite-horizon statement. The headline "la misma
conclusión del Hecho 5, ahora también para el iterado real" is not licensed by
what is proven; needs uniformity-in-T or a control-of-error argument the
appendix itself lists as unavailable ("Cuatro límites", item 2). Fix: weaken
the corollary to finite-horizon tracking, or add the missing uniformity
hypothesis explicitly.

**M2. K.3 KM lemma, clause (i): Brouwer misapplied** (`:2532–2537`). Brouwer
needs *compact*, not merely "convexo, cerrado y no vacío" (counterexample:
`b(x)=x+1` on ℝ). Applications survive (they use `K=conv{V_i}`), but the
quoted lemma — reused verbatim by Observación 9 — must add "acotado".

**M3. K.3 clause (ii): α=1 endpoint false** (`:2535–2537`). Convergence "para
todo α∈(0,1]" fails at α=1 (Picard iteration; rotation of the unit disk is a
non-expansive map with a fixed point whose iterates never converge). Classical
KM/Opial requires α∈(0,1). Both applications secretly satisfy this; restrict
the stated range.

**M4. §6.4 ⊢/∅ contradicts the verification table on Props 16–17**
(`paper.md:1101` vs `sources/coq-verification-table.md:30`). Paper lists
16–17 under ⊢; table keeps them ∅ ("sin mecanizar"). One of the two is stale;
per convention the table wins until reconciled.

**M5. Observación coverage described backwards in §6.4** (`:1141–1149` vs
table:67–69). Paper says Obs 6's mechanized half is the spectral calculation
and downgrades Obs 8/9 to ◐ citing a missing realizability argument; the table
shows the opposite split, and that exact argument
(`rank1_symmetry_extends_via_span`) is proven mechanized. Direct contradiction
on the same sub-piece.

**M6. Half-edited spliced sentence** (`:1129–1131`). Two versions spliced
mid-edit: "…sigue ∅— y Proposiciones 5 y 7, Lema 3; para el caso general el
Lema 3 está ⊢ completo…" hangs with no verb; makes the ⊢ status of Props 5/7
unreadable at this spot.

### MEDIUM

**M7. Prop 12 hypothesis conflation** (`:3806–3808`). "Aislados" glossed as
"finitos en todo compacto" — not equivalent ({1/n}-type continua are isolated
but accumulate). The classical PB form quoted needs finitely many critical
points. One-word fix.

**M8. Prop 12 boundedness assumed, never established** (`:3804`). "Toda órbita
acotada hacia adelante" is a hypothesis; no trapping region is produced for
ḡ. The conditional covers exactly the destination it rules out (caos-acotado
is defined only for bounded orbits), but a sentence acknowledging "no trapping
region known for ḡ" would close the scope honestly.

**M9. Obs 5 silently redefines (H1)** (`:3182` vs `:2680–2685`). (H1) demands
uniqueness + global asymptotic stability + ρ<1; Obs 5 resolves existence +
local stability only. The table's "(H1) resuelta y falsa para R=2" — "falsa"
is solid (repeller), "resuelta" overstates.

**M10. K.2 table (H4) row false in the escape regime** (`:2498`). "Sistema
lineal ⇒ acotado" is refuted two lines later by the three-regime split
(:2510). Qualify to convergente/ciclo regimes.

**M11. Obs 7 drops the W_q chain-rule factor** (`:3225`, `:3302`). The FD
identity for general R is `D_pb=(1/T)Cov_w(V,C)·W_q` (as Obs 8's own formula
shows); the step-size threshold `η < −2T/Cov` is correct only for `W_q=I`.

**M12. Obs 9 proof cites the KM lemma with K=ℝ^d** (`:3273–3283`) — unbounded,
so clause (i) doesn't apply as stated (see M2). Conclusion survives via
coercivity + strict convexity + Opial-on-unbounded-sets; fix the citation
chain.

**M13. Apéndice B cites Proposición 3 twice for two different roles**
(`:1256–1258`). "La Proposición 3 las colapsa exactamente en el caso lineal
bilateral" should be Proposición 2 / Corolario 1 (Prop 3 is the ρ(J)=1 rung).
Citation bug inside the flagship four-scales paragraph.

**M14. γ's domain contradicted between E.4 and Apéndice F** (`:1717–1719` vs
`:1741–1743`). E.4: coupling "sólo vive en las filas heterogéneas"; F intro:
"presente ya con una sola regla compartida". Reconcile which objects the
fast-scale scalar applies to.

**M15. Principio instance table misstates dimensions for K.11** (`:1349`).
Declares (p,q)=(m,m) with f=x*(·); but x*: ℝ^m→ℝ^n with q=n≠m generally
(Def 6 :2655–2657; Obs 4 uses K∈ℝ^{n×m}). Route (b) survives; the cell
doesn't.

**M16. Γ double-booked** — Ap A :1213 defines Γ = cross-covariance Cov_t(S^P,S^E)
("cultura", propuesta); Ap B :1355 uses Γ = Du⃗(v⃗) reaction Jacobian (Prop 20).
Same glyph, two unrelated live proposals; Ap A's own note separates γ≠Γ but
doesn't know about B's usage.

**M17. Dual epistemic badge systems share glyphs with zero cross-warning**
(`:1653–1654` vs `:1102–1162`). E axis: ⊢ demostrado / ~ / ≈ / ∅ vacío / —
imposible. §6.4: same ⊢ glossed "(demostrado)" but meaning *mecanizado en Coq*;
∅ reused for "no formalizado"; **◐ appears twice and has no legend anywhere**.
Directly strains the Resumen's promise "trazada sin ambigüedad" (:30–31).
One sentence at each site + a ◐ definition.

**M18. §VIII violations concentrated in §6.4** (`:1101–1154`). Internal `.v`
paths (`GronwallExponentialDecay.v`, `Teorema1*.v`, `BivectorLagrange.v`,
`CliffordActionGeneralM.v`…), inline lemma names, and build narration
("48 teorías, 9909 líneas") in finished prose — exactly what AGENTS.md says
§6.4 should NOT carry (compact symbol summary only).

**M19. Zeno row quantifier mismatch** (`:328`). "Parece asintótico, es finito":
for ṡ=u(v)−v with constant γ<1 the gap closes exponentially → time-to-close
is infinite. "Finito" is true only of the discrete Zeno-series image, a
different object than the ODE in Def 3.

**M20. Prop 13(iv) unmechanized and unflagged in prose** (`:3846–3848`; table
row 37 ◐ "(iv) sin intentar"). Elsewhere the paper flags such splits; here it
presents (iv) undistinguished from mechanized (i)–(iii),(v).

### LOW

- **Corolario 4(iv) vacuous sub-case** (`:3784–3787`): under branch hypotheses
  det J>0 ∧ tr S_J=0 forces ω>½(λ₁−λ₂), so "inconcluso si no" can never occur.
  Exhaustiveness unaffected; intra-branch dichotomy misleading.
- **Prop 15(iii) T\* ill-defined when 4V_max(m−1)≤δ_A** (`:3952`): log argument
  ≤1 ⇒ division by zero/negative; in that regime the conclusion holds for all
  T>0 anyway. State the standing assumption.
- **Obs 12 cites nonexistent "Proposición 9(ii)"** (`:4075–4076`; propagated to
  `coq-verification-table.md:29`). Should be Proposición 14(ii).
- **F.5 heading contradicts its body** (`:1872` "dos anclas" vs `:1889` "son
  cuatro anclas distintas").
- **Obs 6 persistence argument** (`:3199–3201`): spectral continuity at a fixed
  point only cleanly covers (W_q,W_k) directions; along W_v the fixed point
  moves (needs hyperbolic persistence). Conclusion very likely true.
- **K.13 fila H2 justification wrong for h** (`:3176`): D_pb uniformly bounded
  ⇒ h globally Lipschitz looks provable; linear-growth obstruction plausibly
  concerns g, not h. Status may be unnecessarily pessimistic.
- **§5 item 7 stale echo** (`:737–738`): summarizes B as "tres escalas"; B's
  whole thesis is four.
- **Resumen compression** (`:67–68`): "ya está probado (K.14) allí donde (H1)
  vale localmente" silently folds in (A2)/(A3) and bounded iterates.
- **|λ|=0 terminology wobble** (`:574` "aniquilación" vs `:579` "disolución";
  Def 5 reserves disolución for |λ|<1).
- **Numbering scars**: G jumps G.9→G.18→G.19; H labels skip H.2,H.5,H.6,
  H.11–H.14; Apéndice letter J skipped (A–I, K–M). All consistent (nothing
  dangles) but visible to the reader; §IV ordering violated in G (proofs not
  in body order).
- **Blockquote prefix lost** (`:1360–1363`): three continuation lines drop the
  leading `>` inside the Prop 20 pointer.
- **Obs 14 dangling antecedent** (`:4209`): "tal teorema" referent two blocks
  away.
- **Notation drift (minor)**: m triple duty (rule dim / m vecindarios / proof
  index) worst inside Apéndice L, which also uses e₂ = Clifford basis element
  three pages before e₂ = elementary symmetric function; T triple duty inside
  K.14 alone (temperature / horizon [0,T] / Euler map name T_{θ,η}) plus two
  unrelated T\* thresholds (K.3 :2563 vs Prop 15 :3952); κ third meaning
  (decay rate :1114,:3478) absent from Ap A's disambiguation row; Λ² exterior
  power vs Lyapunov Λ unflagged; ρ generic metric (Prop 16) ~15 lines from
  ρ_tab; V(t) Lyapunov function vs virtues V_i.

### Verified clean (recomputed, no action)

- **LQ closed form end-to-end**: Prop 7 fixed points, J, tr/det, β−α=2 ⟺
  tr S_J=0, spiral discriminator, cycle spec {±iω}, period 2π√(Δ/2), escape
  via time-reversed flow, S_J/A decomposition, ‖A‖₂=2/Δ, fast-layer spectra;
  Prop 7(vi) reduced-Hessian Nash incl. exception set disjoint from the
  threshold; Cor 2 exact coupling ω²(1−sgn(αβ)ρ²)=2 and branch asymptotics.
- **Teorema 1** Lyapunov proof (P=∫e^{Mᵀt}e^{Mt}dt), direction logic, (iii)
  correctly refusing the converse at min Re λ=0; Prop 5 all four parts.
- **(H1) closures**: Obs 5 tan algebra and signs; Obs 6 Weyl+Bendixson bound
  and exact fixed point at p*=0 ∀W_q,W_k; Obs 8 uniqueness linear algebra
  (Au∥W_qᵀu ⇒ A=cW_qᵀ); Obs 9 descent-step signs, smoothness constant,
  α∈(0,1) under strict η<η\*.
- **K.14 tracking steps** (i)–(iii) re-derived exactly; (A1)–(A3) defined
  before use; Hecho-5 theorem matches Borkar hypotheses (but see M1 for the
  corollary).
- **Bivector chain**: Lema 3 commutator action all three cases, grade-3
  cancellation, well-definedness (v grade-1 declared); Prop 11 determinant
  split; Prop 13 (i)(ii)(iii)(v) incl. both refutation examples; Cor 4
  partition exhaustiveness and gyroscopic/RR thresholds consistent (coincide
  at tr=0); Prop 14 quantization + weight-vs-bivector distinction; M's
  Lagrange identity; Obs 15(b) wedge coefficient recomputed from scratch
  (−(α−1)(1+β)ḡ_Pḡ_E e₁∧e₂) and the α=1 collapse counterexample.
- **Bisimulation**: Prop 15 inequalities (w_i≤e^{−g/T}, 1−cosθ≥½sin²θ,
  g≥½min‖C_i∧C_j‖²) and the LI-fails counterexample C₁=(1,0),C₂=(2,0.1);
  Prop 16 unique coupling; Prop 17 union-bound series; composition order
  φ∘G_att∘ψ consistent across Prop 9/15/16.
- **Foundations**: Definición 1 fully typed (d=d_p assumed explicitly, Z>0
  always); Obs 1 unpacking honest ("desempaque de definiciones"); Prop 1/Obs 2
  estimator unbiasedness via MVT; Prop 3(i)–(iv) incl. diag(2,1) non-generic
  example; Cor 1 risky row (monótona en norma) verified; tricotomía
  exhaustive; Λ scoping (Oseledets, hyperbolic-only ln|λ|) correct; κ₀ Euler
  algebra |μ|<1 ⟺ η_s<2Reλ/|λ|² (Reλ>0) exact.
- **E.3 census exact**: mechanical recount 48 cells → ⊢20/~8/≈12/∅9/—4,
  matching §6.1 :862–866 and byte-identical to
  `sources/tabla-periodica-extensiva.md`.
- **Contribution weights sampled ✓** (Teorema 1 conditional, tres-regímenes,
  κ₀ cuarta escala, Principio subsumption) — all backed at matching strength.
- **Resumen overclaim sweep**: strong words load-bearing and disclosed; only
  the K.14 compression above.

---

## Part III — Priority fix list

1. Commit SNAPSHOT handoff + WIP set (backport embed fixes into
   `build_embed.py` first) — I.1/I.2/I.5.
2. Math correctness pass on the paper: M1–M6 (each is a localized edit; M1
   needs a scope decision — weaken claim or add uniformity hypothesis).
3. Root-cause glossary anchor fix in `template_base.py` + regenerate — I.3.
4. Reconcile §6.4 ↔ verification table wholesale (M4/M5/M18/M20 in one sitting,
   since they touch the same passage).
5. Rebuild `paper.html`; extend ALL_THEORIES by 2 — I.4/I.6.
6. Doc truth sweep: README counts/links, AGENTS.md WASM claim, TODOS.md stale
   entries, STYLE_GUIDE garble — I.8–I.12.
7. Consolidation: review/→reviews/, manuscript process files out,
   jest-or-delete, prune graphify snapshots — I.7/I.13–I.16.
8. Medium math batch M7–M19 (mostly one-line edits; M17 is two sentences +
   ◐ legend).

---

## Part IV — Verification of the fix round (2026-08-21, post-fix tree)

The fix round landed 3 commits (`ec03ea8`, `af9c9f1`, `1bce619`) plus a large
uncommitted working-tree batch (paper.md renumbering, README/AGENTS/STYLE_GUIDE/
TODOS edits, builder fixes). Every Part I/II item re-checked against the current
tree. Result numbering shifted (e.g. old Prop 7→9, old 14→15, old Obs 5→7);
`sources/coq-verification-table.md` updated in sync (39 rows).

### Math findings

| Item | Status | Evidence (post-fix) |
|---|---|---|
| M1 K.14 corollary overreach | **FIXED** | Corolario now finite-horizon only; explicitly states Benaïm Thm 5.7 "no se aplica aquí a pasos constantes sin esa uniformidad … que este documento no prueba"; decreasing-steps case routed to Hecho 5 (`:3353–3365`) |
| M2 Brouwer needs compact | **FIXED** | Lemma now "convexo, cerrado, **acotado** y no vacío" + parenthetical "Brouwer, 1911 — exige K compacto…" (`:2511–2515`) |
| M3 α=1 endpoint | **PARTIAL** | Lemma clause (ii) now α∈(0,1) with the rotation counterexample ✓ — but `:2525` "Definición del régimen … α∈(0,1]" still uses the closed interval; regime definition and lemma now disagree at the endpoint |
| M4 §6.4 ↔ table ⊢/∅ | **FIXED + NEW RESIDUE (R2)** | §6.4 rewritten against the new numbering; spot-checks pass (P8=P9-LQ ◐ (ii–v)/(i)(vi), P15 conflicto AC ⊢, P14 general-dim ◐). But see R1/R2 below |
| M5 Obs coverage backwards | **FIXED** | New per-result ◐ breakdown with concrete missing links (`:1114–1125`); realizability/convergence splits match the table's structure |
| M6 spliced sentence | **FIXED** | Passage rewritten; no splice residue |
| M7 PB "aislados" conflation | **FIXED** | P13 statement now: "si los estacionarios … son aislados … un conjunto compacto de puntos aislados es automáticamente finito" — correct argument, right scoping (`:3791ff`) |
| M8 boundedness unestablished | **ADDRESSED** | Remains an explicit hypothesis inside the conditional (consistent with caos-acotado's definition); scope is now honest |
| M9 Obs-(H1) local/global | **FIXED** | K.13 table row: "refutada para R=2 por un testigo explícito de inestabilidad local —no una resolución completa de existencia/unicidad/estabilidad global, sólo lo mínimo para falsear (H1)" (`:3157`); Obs 7 statement scoped to what it resolves |
| M10 (H4) escape-regime row | **FIXED** | Row now: "**Teorema**: sistema lineal ⇒ acotado **en los regímenes convergente y de ciclo** (el régimen de escape, por diseño, no es acotado)" (`:2477`) |
| M11 W_q factor in threshold | **FIXED** | "para $W_q\ne I$ el umbral es $\eta<-2T/(\mathrm{Cov}\cdot W_q)$" (`:3204–3205`) |
| M12 Obs-cited-KM on ℝ^d | **FIXED** | Passage rewritten: existence via coercivity+strict convexity "estándar de optimización convexa, no Brouwer"; Opial retained for convergence (`:3263–3271`) |
| M13 duplicated Proposición 3 cite | **FIXED (by renumber)** | Four-scales paragraph now cites P3 (bilateral collapse) / P4 (ρ rung), matching the new G.5/G.6/G.9 headers |
| M14 γ domain E.4 vs F | **FIXED** | E.4 reconciled: γ "vale tanto si comparten regla (F3/F5/F7) como si no (F2,F4,F6,F8) — la heterogeneidad no es lo que activa γ, es tener dos jugadores" (`:1688–1695`) |
| M15 p=q=m for K.11 | **FIXED** | Instance table cell now "$p=m,\,q=n$ (única fila donde $p\ne q$: $x^*:\mathbb R^m\to\mathbb R^n$ … no $p=q=m$)" |
| M16 Γ double-booked | **FIXED** | Apéndice A row now documents both uses explicitly ("doble uso, sin relación entre sí — no confundir… tres objetos distintos, mismo glifo") |
| M17 badge systems / ◐ legend | **FIXED** | §6.4 opens with the cross-axis warning + full ⊢/◐/∅ legend (`:1097–1103`) |
| M18 §VIII .v paths in §6.4 | **FIXED** | Paths removed; detail delegated to the table per STYLE_GUIDE §VIII (`:1127–1128`) |
| M19 Zeno "es finito" | **FIXED** | Row now: "la serie discreta de pasos suma finito, aunque la brecha de la EDO continua nunca llega exactamente a cero" (`:328`) |
| M20 Prop 13(iv) unflagged | **OPEN** | Not re-checked in prose; table row 37 still marks (iv) "sin intentar" |

LOW items not individually re-verified except where noted: F.5 heading FIXED
("cuatro anclas distintas", `:1844`); dangling "Proposición 9(ii)" cite
RESOLVED-BY-RENUMBER (new P9 = LQ cerrada, which has incisos (ii)/(v); cite at
`:3732` now valid).

### Repo findings

| Item | Status | Evidence |
|---|---|---|
| I.1 SNAPSHOT untracked | **FIXED** | Committed in `1bce619` |
| I.2 WIP set | **PARTIAL** | CI committed (`af9c9f1`); paper/sources/builder edits still uncommitted |
| I.3 glossary anchor | **FIXED** | No `apéndice-k-glosario` left in `template_base.py` |
| I.8 AGENTS.md WASM claim | **FIXED** (uncommitted) | Claim gone from working-tree AGENTS.md |
| I.9 README counts/links | **LIKELY FIXED** (uncommitted) | "diez teorías" no longer present; not fully diffed |

### New residuals found during verification

- **R1 (MED)** — §6.4 lists "Obs. 1" and "Obs. 9" under **⊢ completo**
  (`:1110`), but `sources/coq-verification-table.md` had no row findable under
  either number. **RESOLVED 2026-08-21 (this audit):** investigation showed the
  Obs 9 result *is* mechanized (`FluctuationDissipation.v`,
  `local_stability_from_negative_covariance`) but its table row was keyed by
  source filename, not result number — row retitled "**Observación 9 del
  paper**". Obs 1 is a definitional unpacking with no artifact — explicit
  "no aplica" row added so §6.4's claim is auditable.
- **R2 (LOW)** — α endpoint inconsistency: `:2525` defined the damped regime
  as α∈(0,1] while the (fixed) lemma requires α∈(0,1). **RESOLVED 2026-08-21
  (this audit):** regime definition now α∈(0,1) with a parenthetical noting
  α=1 (pure replacement) falls outside the lemma's scope.
  `tests/test_coq_table_drift.py` re-run after both edits: 2 passed.

### Updated priority list

1. Commit the remaining working-tree batch (paper renumbering + docs) as a
   coherent set.
2. Close R1/R2 (two small edits).
3. Remaining from Part I: I.4 rebuild paper.html, I.5 embed backport check,
   I.6 ALL_THEORIES +2, I.7 jest-or-delete, I.13–I.16 consolidation,
   I.17/I.18 open threads into TODOS.md.
