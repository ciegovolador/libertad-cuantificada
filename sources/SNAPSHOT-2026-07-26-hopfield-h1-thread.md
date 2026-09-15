# Snapshot — H1/Hopfield residual-instability thread (2026-07-26)

Point-in-time status of the thread opened in `hopfield-energy-bridge-h1-h4.md`.
Written because the thread now spans three Coq files, two adversarial checks,
and multiple candidate resolutions — worth a single index before pushing
further. This is a snapshot, not a replacement for the source files; if it
disagrees with them later, they win.

## The question this thread answers

Is (H1) — global stability of the fast layer, paper.md L563 — true for the
paper's own softmax-attention instance? Never claimed proven by the paper
(table L879: "Conjeturada"). This thread turned "unknown" into three concrete,
Coq-verified facts.

## The three results, as they stand right now

| # | File | Claim | Status |
|---|------|-------|--------|
| 1 | `coq/theories/HopfieldResidualInstability.v` | Paper's literal recursion $p_{t+1}=p_t+\eta b_t$ (Definición 1, L145) is globally **unstable** on the paper's own N=2 centered example: $\lvert F(p)\rvert>\lvert p\rvert$ for every $p\neq0$ | Compiles clean, 0 admits. Confirmed 2026-07-25 (had existed uncompiled since an earlier session). |
| 2 | `coq/theories/AttentionNonExpansive.v` | $b$'s Jacobian is bounded, $\lvert db/dp\rvert\le\lvert V_+-V_-\rvert/(2T)$ for all $p$; consequently $b$ is non-expansive whenever $2T\ge\lvert V_+-V_-\rvert$ | Compiles clean, 0 admits. Committed 2026-07-23. |
| 3 | `coq/theories/RelaxationContraction.v` | The *relaxation* reading of the same update, $p_{t+1}=(1-\eta)p_t+\eta b_t$ — motivated by Apéndice C's own "relajación al equilibrio" language, not an invented patch — has a uniformly bounded contraction-rate derivative, $\lvert dG(p)\rvert\le1-\eta(1-\lvert V_+-V_-\rvert/(2T))<1$ for every $p$, whenever $2T>\lvert V_+-V_-\rvert$ strictly | Compiles clean, 0 admits. New 2026-07-26. Adversarially reviewed (independent agent), verdict SURVIVES. |

All three are N=2, centered ($V_+=-V_-$), closed-form instances — matching the
one worked example Apéndice C actually solves. None are general-N yet.

## What's proven vs. what's still a gap

**Proven (machine-checked):** the derivative-level facts in the table above.

**Not mechanized, by explicit choice, matching this project's disclosure norm
(see `AttentionNonExpansive.v`'s own header):** lifting result #3's pointwise
derivative bound to an actual global-convergence theorem needs the mean value
theorem. Classical, citable, not Coq-verified here. This is the single
largest remaining gap in the "Option C fixes it" story.

## Candidate resolutions on the table, ranked by how much they change

1. **Cheapest — sharpen one table cell.** paper.md L879, "(H1) Estabilidad
   capa rápida | Conjeturada" → note it's disproven for the residual N=2
   centered case specifically. Zero structural risk.
2. **Prose note near (H1)'s definition (L563).** Explains the counterexample
   and points to Option C as a candidate resolution, without touching
   Definición 1's formula. Still doesn't commit the paper to anything new.
3. **Close the Banach/MVT gap in Coq.** Would upgrade result #3 from "bounded
   derivative" to "provably converges globally, geometrically." Real,
   scoped, self-contained proof work — doesn't touch paper.md at all.
4. **Rewrite Definición 1 itself** to the relaxation form. The only option
   that changes what the paper claims to model — trades the literal residual
   connection (Vaswani-motivated) for a damped/relaxation reading
   (predictive-coding-motivated) that happens to *also* be a defensible
   reading of the paper's own Apéndice C prose. Requires re-auditing every
   downstream reference to Definición 1's exact formula before it's safe.

**None of these four are applied yet.** All require the explicit go-ahead
this project's process has required at every step so far.

## Also flagged, not yet started

- Generalizing results #1 and #2 beyond N=2 to general N regions — would
  need re-deriving with sums over $R$ regions instead of a closed tanh form.
  Not attempted; no blocker found, just not done.
- `DELTA_RULE_INTEGRATION_PLAN.md` §3's "Camino recomendado: sólo A" line is
  stale relative to its own §2 (which already reopened Candidate B on
  2026-07-23) — flagged in the KL-filter integration pass (2026-07-25),
  still unresolved, unrelated to this thread but adjacent.

## Files touched by this thread so far (all still uncommitted except where noted)

- `coq/theories/HopfieldResidualInstability.v` — pre-existing, now confirmed compiling (no edit needed)
- `coq/theories/AttentionNonExpansive.v` — committed 2026-07-23 (unrelated prior session)
- `coq/theories/RelaxationContraction.v` — **new, uncommitted**
- `coq/_CoqProject` — **modified, uncommitted** (registers the new file)
- `sources/hopfield-energy-bridge-h1-h4.md` — **modified, uncommitted** (status updates through this snapshot's writing)
- `manuscript/paper.md` — **untouched** by this entire thread
