# Snapshot — full session state, all tiers (2026-07-27)

Point-in-time index across both threads this session touched: (H1)/Hopfield-residual-
instability, and the γ↔|λ| zero-diagonal bridge. Supersedes
`SNAPSHOT-2026-07-26-hopfield-h1-thread.md` in scope (that one only covered the H1 thread
before the zero-diagonal thread expanded); that file is left as-is, not deleted, for its
own historical detail. This snapshot exists so a future session can pick any tier without
re-deriving the whole map. If it disagrees with the actual source files later, they win —
this is a snapshot, not authoritative.

## Applied to `paper.md` this session

- Apéndice C: KL-filter/variational-free-energy paragraph (softmax = unique minimizer of
  𝓕[q], gap = T·KL(q‖w)≥0). Commit `38e5b78`.
- §4.5.1: "El umbral rápido-lento" — descriptive name + framing paragraph for (H1) as the
  transition object between the instantaneous conducta and the slow rule-game.
- §4.5.7bis: "Régimen amortiguado" — parallel subsection closing (H1) for a damped/
  Krasnoselskii-Mann-style fast-layer wiring, general-N (Brouwer+Opial) plus a stronger
  N=2 Banach/geometric-convergence result from this session.
- Bibliography: +3 entries (Brouwer 1911, Opial 1967, Page-Brin-Motwani-Winograd 1999),
  full renumbering (121 entries), incidentally fixed a pre-existing numbering gap.
- §6.4 Coq coverage stats updated (40 theories, ~7300 lines) and corrected to be honest
  about the one file with real `Admitted`s (`DeltaRuleSequence.v`, uncited, see Tier 0).

None of this is committed to git yet — all staged in the working tree.

## Tier 0 — bugs, zero mathematical risk — ALL THREE ITEMS CLOSED/MOSTLY CLOSED (2026-07-27)

1. **✓ FIXED. `coq/theories/H1ExactCriterionN2.v` now compiles clean** (exit 0, 0 errors,
   confirmed on independent reruns). Two real bugs, both distinct from the duplicate-import
   issue fixed earlier: (a) `nra` "Cannot find witness" in `dbattn_neg_in_caseB` — a triple
   product (negative × positive × positive) `nra` couldn't close in one shot; fixed by
   splitting into two pairwise `assert`s. (b) A genuine structural bug, NOT the `nra` class:
   `case_B_stability_iff` was stated over the fixed section `Variable eta`, so
   `exists_stabilizing_eta_range`'s attempt to `apply` it at a different local `e` failed to
   unify ("Unable to unify ... eta ... with ... e ..." — section variables are not
   implicitly universally quantified *inside* their own section). Fixed by re-stating the
   lemma with an explicit `(e : R)` parameter instead of relying on `eta`. Worth remembering
   for future debugging: not every jsCoq failure in this codebase is the `nra`-witness bug
   — check the error text before assuming.

2. **✓ FIXED. `coq/theories/DeltaRuleSequence.v` now has 0 `Admitted`**, both closed
   (2026-07-27), confirmed compiling on independent reruns. `equilibrium_is_fixed_point`
   needed a nonzero-denominator fact derived from an `Rabs` hypothesis via a plain
   `Rcase_abs` split — small. `convergent_limit` needed a real geometric-decay argument:
   closed on the *first* compile attempt using Coq.Reals' own `pow_lt_1_zero` (confirmed
   present in this jsCoq build — worth knowing it exists for future geometric-series proofs
   in this codebase) plus the algebraic identity `S_seq n - L = coeff^n * (S0 - L)` derived
   from the file's own `closed_form` theorem, and the standard `eps/(C+1)` trick to avoid a
   case split on whether `S0 = L`. This file was never cited in `paper.md`, so nothing
   downstream needed updating.

3. **Still open — scope decision, not a bug.**
   **✓ MOSTLY CLOSED (2026-07-27), no library needed after all.** Investigated adding
   Coquelicot/mathcomp per explicit instruction ("add library") — confirmed infeasible in
   this environment: jsCoq 0.17.1 ships only 6 prebuilt packages, no contribs, and building
   one needs native `coqc` (absent, same constraint as everywhere else in this project).
   Instead: the actual mathematical content of the Cauchy-Schwarz link, once the operator
   norm is tested against unit vectors, reduces to the **weighted Cauchy-Schwarz
   inequality** for scalar random variables — a finite-sum `sum_f_R0` fact needing no
   library, same as Popoviciu. Formalized from scratch (new section
   `WeightedCauchySchwarz` in `PopoviciuVarianceBound.v`): two new generic `sum_f_R0`
   helpers (sum-of-nonnegs-is-nonneg, sum-of-nonnegs-zero-implies-each-zero), the
   degenerate case via `Rmult_integral`, a quadratic-nonneg identity, and the headline
   theorem via the standard `t := Cov/Var(Y)` substitution. Compiles clean, 0 real
   `Admitted`, confirmed on independent reruns. **What's still genuinely open, narrower
   than before**: packaging this scalar inequality as a literal statement about the
   operator norm's sup-over-unit-vectors definition — that one packaging step still needs
   real vector-space machinery.

## Tier 1 — DONE this session

§4.5.7bis, described above. Nothing left in this tier from the original triage.

## Tier 2 — narrow, safe, paper-ready if wanted (not yet applied)

- N≥3 instability-fails-to-generalize (`HopfieldResidualInstabilityN.v`) could get a
  one-or-two-sentence addendum near Observación 9 noting it doesn't generalize past N=2.
  Adversarially confirmed, corrected (2026-07-26). Not proposed to `paper.md` yet — every
  step of the zero-diagonal/γ↔|λ| thread (see below) is *sources/*-only so far, nothing
  from that whole line of work has ever touched the paper.

## Tier 3 — CLOSED (2026-07-27)

The two-player zero-diagonal instance (`TwoPlayerZeroDiagonalInstance.v`) went through
adversarial review and **SURVIVED WITH MAJOR CORRECTIONS** — the biggest finding of any
adversarial pass this session. The theorems (`bP_self_deriv_at_0=0`,
`bE_self_deriv_at_0=0`, cross-derivatives, `battn_keychannel_inert`) were all confirmed
correct — but the file's own framing conflated two different objects: it labeled
derivatives of the *behavior* map $b$ as if they were the *state* map $F$'s Jacobian
entries (the object Proposición 3(i)/4 actually define the zero-diagonal bridge over).
Under the paper's real residual dynamics, $F=p+\eta b$, so $\partial F/\partial p=1$ at
this fixed point, not $0$ — the clean $\lambda^2=J_{pE}J_{Ep}$ bridge does **not** hold
there as originally claimed. Real fix found, not a dead end: under **replacement**
dynamics ($\lambda'=1$, $F:=b$ directly — Opción B / Hopfield-Ramsauer, already a live
thread in the H1 file), the exact same already-proven theorems give a genuinely
zero-diagonal $F$. Corrected in both `sources/gamma-lambda-zero-diagonal-criterion.md` and
the `.v` file's header; re-verified compiling clean after the fix (comment-only changes,
no theorem touched). A minor false claim (failed-first-attempt "documented in the Coq file
as a comment") was also caught and corrected — it wasn't there.

## Tier 4 — genuinely open research, no near-term paper.md payoff

- A *stronger* two-player zero-diagonal instance where attention's own selectivity
  mechanism (not just the value channel) is load-bearing — explicitly left open by the
  agent that built the current (weaker) instance.
- The general bisimulation-metric construction for §5 ítem 2 — only one scalar 1-cell
  instance has been probed; the actual open problem asks for a general construction.
- Extending non-expansiveness past the Popoviciu-only partial result (Tier 0 item 3, if the
  dependency decision goes the "add a library" way, this becomes tractable; otherwise it
  stays open indefinitely).

## Full file inventory, all threads, this session

**New Coq files** (`coq/theories/`): `HopfieldResidualInstabilityN.v`,
`PopoviciuVarianceBound.v`, `RelaxationContraction.v`, `RelaxationGlobalContraction.v`,
`ZeroDiagonalAttentionInstance.v`, `ZeroDiagonalFisherDegeneracy.v`,
`TwoPlayerZeroDiagonalInstance.v`. All compile clean except the pre-existing
`DeltaRuleSequence.v` (unrelated, Tier 0 item 2) and `H1ExactCriterionN2.v` (Tier 0 item 1,
newly broken by discovering the duplicate-import bug, not newly caused by it).

**Modified sources**: `sources/hopfield-energy-bridge-h1-h4.md` (H1 thread, now very long —
read section headers, not linearly),
`sources/gamma-lambda-zero-diagonal-criterion.md` (γ↔|λ| thread, same advice),
`sources/network-science-combinatorial-bridge.md` (Priority-2 origin + the η:=0 precision
fix), `sources/h1-exact-criterion-n2-attention.md` (bug note),
`sources/coq-verification-table.md` (new row for §4.5.7bis).

**Tracking doc**: `reviews/content/H1_H4_FINDINGS_INTEGRATION_PLAN.md` — the authoritative
"what's applied vs. staged" ledger for the H1 thread specifically. No equivalent tracking
doc exists yet for the γ↔|λ| zero-diagonal thread (everything there is only inside
`sources/gamma-lambda-zero-diagonal-criterion.md`'s own dated sections) — worth creating
one if that thread ever gets close to a `paper.md` application.
