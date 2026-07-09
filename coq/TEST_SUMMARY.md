# Coq Formalization: Proof Status (verified 2026-07-09)

**This file previously claimed "Coq not installed" as the only gap and listed
11 results as "✅ Proven" based on files that were never run through any Coq
checker.** On inspection those files were not valid Coq at all: Lean 4 tactic
syntax (`have`, `obtain ⟨...⟩`, `<;>`) mixed into `.v` files, unresolved `?`
holes in type signatures (`Matrix.t R ? ?`), and load-bearing hypotheses
declared as `True` instead of actual content. None of it had ever compiled.
This version reports what has genuinely been checked, using `coq/check.sh`
(jsCoq/WASM, no system Coq or sudo needed — see `README.md`).

## Theory files (`theories/`), current state

| File | Status | Content |
|------|--------|---------|
| `FieldTheory.v` | ✅ compiles, 0 admits | Observacion 1 (`slogan_identity`), real proof over finite sums |
| `Pursuit.v` | ✅ compiles, 0 admits | Observacion 2, Proposicion 2 (real MVT from `Coq.Reals`) |
| `Continuation.v` | ✅ compiles, 0 admits | Proposicion 3(i,iii,iv), Corolario 1 full sign table; Prop 4 (general n) explicitly out of scope, not stubbed |
| `Stage4.v` | ✅ compiles, 0 admits | Proposicion 7 (2x2 Routh-Hurwitz from scratch), Proposicion 8 (LQ case: J, tr, det, all 3 regimes, cycle frequency, S+A); Lema 2/Teorema 1 (general n)/Hecho 5 (Borkar) explicitly out of scope |
| `Bisimulation.v` | ✅ compiles, 0 admits | Lema 1, real from-scratch pigeonhole proof (no `Finite` typeclass, no admitted lemmas) |
| `Classification.v` | ✅ compiles | Taxonomy types only (Destiny, EpistemicStatus, F1-F8) — data, not theorems |
| `PeriodicTable.v` | ✅ compiles | Block A/B tables as data, reusing Classification's types via `Require Import Libertad.Classification` |
| `ThreeReadingTable.v` | ✅ compiles | Vocabulary correspondence table (data) |
| `SVDJacobianLyapunov.v` | ✅ compiles | Three-scale-ladder vocabulary (data) |
| `Libertad.v` | not independently checkable via `check.sh` | Imports all of the above; see README's note on the `-Q` logical-root limitation |

Every "compiles" above means: verified standalone via `coq/check.sh
theories/X.v`, exit code 0, zero `Admitted`/`admit`. `PeriodicTable.v` was
additionally verified jointly with `Classification.v` (concatenated, to
substitute for the cross-file `Require` that `check.sh` can't follow — see
README).

## `tests/` directory

**Not touched in this pass.** These files were generated in the same batch
as the originally-broken theory files and were not reviewed here; assume
they have the same class of problems (Lean syntax, broken imports) until
someone checks them the same way the theory files were checked. Do not cite
them as evidence of anything.

## What genuinely required fixing (for whoever touches this next)

Two real bugs surfaced during verification, both now avoided throughout:

1. **This jsCoq/WASM Coq build's `ring` tactic fails on goals containing
   division**, even by numeral constants (`ring` cannot prove
   `(a - a) / 4 = 0`) — `field` is required instead wherever a division
   survives to the closing tactic. A **real Coq install would very likely
   not have this limitation** (`ring` normally handles constant-denominator
   division); this is specific to the bundled jsCoq build, not a fact about
   Coq in general — re-test with a real `coqc` before assuming it still
   applies.
2. One theorem (originally `A_nonzero_iff`, claiming `A≠0 ⟺ c0-a0≠2`) was a
   genuine math slip, not a tactic issue: `A21 = (2+c0-a0)/(2D)` actually
   vanishes at `c0-a0=-2`, not `c0-a0=2`. Replaced with what the paper
   actually claims (Proposicion 8(v)): `A≠0` *at* the point `c0-a0=2` where
   the trace vanishes (`A_nonzero_at_regime_ciclo`).
