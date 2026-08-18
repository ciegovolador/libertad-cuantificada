# Coq Formalization: *La libertad como acoplamiento*

This directory formalizes the elementary, self-contained results of the paper
("La libertad como acoplamiento", `manuscript/paper.md`) in Coq, using only
`Coq.Reals` (the standard library) — no MathComp, no Coquelicot. That is a
deliberate scope decision, not an oversight: see "Why no MathComp/Coquelicot"
below.

## Structure

```
coq/
├── _CoqProject
├── dune
├── check.sh              # headless verifier (see "How to check" below)
├── theories/
│   ├── FieldTheory.v      # Observacion 1 (b = S/Z), real proof
│   ├── Pursuit.v          # Observacion 2, Proposicion 2 (real MVT), real proofs
│   ├── Continuation.v     # Proposicion 3(i,iii,iv), Corolario 1, real proofs;
│   │                      # Proposicion 4 (general n) explicitly out of scope
│   ├── SlowRuleGameLQ.v           # 2x2 Routh-Hurwitz (from scratch; feeds Proposicion 13/
│   │                      # the 2x2 instance of Teorema 1, NOT Proposicion 7 --
│   │                      # Proposicion 7's own general-dimension Bendixson
│   │                      # bounds are out of scope, see SlowRuleGameLQ.v's header),
│   │                      # Proposicion 8 (LQ case, closed form), real proofs;
│   │                      # Lema 2 / Teorema 1 (general n) / Hecho 5 (Borkar)
│   │                      # explicitly out of scope
│   ├── Bisimulation.v     # Lema 1, a real from-scratch pigeonhole proof
│   ├── Classification.v   # Taxonomy types (Destiny, EpistemicStatus, F1-F8):
│   ├── PeriodicTable.v    # data, not theorems (reuses Classification's types)
│   ├── ThreeReadingTable.v   # vocabulary correspondence table: data
│   ├── SVDJacobianLyapunov.v # three-scale-ladder vocabulary: data
│   ├── BivectorLagrange.v # Proposicion 10, Proposicion 11 (general d),
│   │                      # Lema 3 coefficient side, GENERAL dimension m
│   │                      # (Parte 2.5: lift/lift_restore/lift_restrict,
│   │                      # wcoef_*), Corolario 2 (LQ case) + action m=2
│   │                      # (iota_*), real proofs, 0 admits; action side
│   │                      # of Lema 3 at general m (Cl(m,0)) out of scope
│   ├── RedQueenIndependence.v    # Two Red Queens independence (RR1 ∧ ¬RR2
│   │                            # and RR2 ∧ ¬RR1 in LQ model, verified
│   │                            # with explicit witnesses)
│   └── Libertad.v         # imports everything
└── tests/                 # smoke-test files per theory -- currently BROKEN,
                            # see warning below; not evidence of anything
```

**`tests/` does not currently compile.** All 9 files under `tests/` fail
`check.sh` (exit 1). `PursuitTests.v` in particular mixes non-Coq syntax
(`use`, `ring_simpl`, `Derivable pt` used as if it were a proposition) with
an `admit.`/`Admitted.` pair (the only `Admitted` anywhere in this repo).
`TEST_SUMMARY.md` already flags this plainly ("do not cite them as
evidence") — the same warning applies here: nothing under `tests/` should
be read as confirming or contradicting anything about `theories/`, which
is the actual, independently-checked formalization.

## What is proved, and what isn't

**Proved, zero admits, verified by an actual proof checker (see below):**
Observacion 1, Observacion 2, Proposicion 2, Proposicion 3(i,iii,iv),
Corolario 1 — but only the modulus column (`|lambda|=sqrt|gamma|` vs. 1); the
destiny column (which regime each modulus range maps to) depends on
Proposicion 3(ii), which is *not* formalized here (see "out of scope" below) —
a 2x2 Routh-Hurwitz engine built from scratch (a minimal `Cplx := R*R` pair
type, no external complex-number library; this feeds Proposicion 13 / the
2x2 instance of Teorema 1, not Proposicion 7 — see the SlowRuleGameLQ.v note above),
Proposicion 8 (the LQ closed form in full: J, trace, det, all
three regimes, the exact cycle frequency, the S+A decomposition — note `J`
enters as a `Definition`, not derived from the free energies; Proposicion
8(i)/(ii)/(vi) are not formalized), Lema 1
(finite + deterministic ⇒ eventually periodic, via a real pigeonhole
argument with no admitted lemmas), Proposicion 10 (all three parts, in
general dimension d: inner-product symmetry, wedge-coefficient
antisymmetry, and wedge-norm-zero ⟺ linear dependence, both directions),
Proposicion 11 (the Lagrange identity ⟨a,b⟩² + ‖a∧b‖² = ‖a‖²‖b‖², in
general dimension d, by induction on the dimension — vectors as `nat → R`
over `sum_f_R0` finite sums, the wedge norm via its component formula, no
Clifford structure needed), Lema 3 restricted to m=2 (the isomorphism
Λ²(ℝ²) ≅ so(2) done concretely with a 4-field matrix record: injective,
surjective onto antisymmetric matrices, linear, zero-preserving, plus the
m=2 matrix-action formula), **Lema 3's coefficient side in general
dimension m** (Parte 2.5: the bijection Λ²(ℝᵐ) ≅ 𝔰𝔬(m) — strict-pair
coefficient functions B_ij (i<j, m(m−1)/2 free) ↔ antisymmetric matrices
on indices 0..m — mechanized via `lift`/`lift_restore`/`lift_restrict`
plus the pure-wedge instance `wcoef_*`; the action side of Lema 3 at
general m, the commutator identity inside Cl(m,0), remains out of scope
since it needs a Clifford-algebra structure not present in Coq.Reals),
and Corolario 2 in the LQ case (the
antisymmetric part of SlowRuleGameLQ.v's Jacobian is `iota` of the single bivector
coefficient B_A = −(2+c0−a0)/(2D); B_A = 0 ⟺ c0−a0 = −2 under |a0·c0|<1)
— all in `BivectorLagrange.v`.

**Explicitly out of scope, and why:** Proposicion 4 in general dimension n
(needs operator norms / Gelfand's formula), Lema 2 (needs the implicit
function theorem for several variables), Teorema 1 in general dimension
(needs Lyapunov-equation existence for general n), Hecho 5 / Borkar's
two-time-scale theorem (a stochastic-approximation convergence theorem —
the paper itself imports this without proving it; so does this
formalization), Proposicion 5's exact T→0 limit and the T>0 bisimulation
metric (need real-analysis limit machinery and a probabilistic
transition-system library), and Lema 3 in general dimension m (the
Λ²(ℝᵐ) ≅ so(m) isomorphism with the Clifford commutator identity
ι(B)v = (Bv−vB)/2 needs a graded Clifford-algebra structure built from
scratch; only the m=2 case — the one Corolario 2 actually instantiates —
is covered, in `BivectorLagrange.v`). All of these need a linear-algebra and/or
real-analysis library well beyond `Coq.Reals` — MathComp/Coquelicot would
supply it, but are not available in the checking toolchain below (see
"Why no MathComp/Coquelicot"). Each file states its own scope explicitly
in a header comment; where something isn't proved, the file says so in
prose and stops — with one narrow, harmless exception: `RouthHurwitzLQ.v` has
`Axiom Fact5_Borkar_two_time_scale_NOTE : True`, a marker for the imported
Hecho 5 (Borkar's two-time-scale theorem, not re-derived by the paper
either). Its type is `True`, so it cannot smuggle in any actual content —
it documents an import, it doesn't stand in for a proof — but it is,
literally, an `Axiom foo : True`, so the stronger claim above ("nothing is
stubbed with...") was inaccurate and has been corrected here.

`Classification.v`, `PeriodicTable.v`, `ThreeReadingTable.v` and
`SVDJacobianLyapunov.v` are taxonomy/vocabulary, not theorems: Inductive
types and data tables (epistemic-status marks, the F1-F8 row types, the
term-by-term reading correspondence), matching the paper's own §5/§6/
Apendice B/C. They compile cleanly but do not claim to prove anything
beyond what the type definitions themselves state.

## How to check: `coq/check.sh` (no sudo, no system Coq)

This environment has no system Coq and no passwordless sudo, so `coqc` isn't
an option. `coq/check.sh` uses **jsCoq** (Coq compiled to WASM/JS,
`npm install jscoq` in `wasm/`) as a headless proof checker instead:

```bash
cd wasm && npm install        # once; installs jscoq into wasm/node_modules (gitignored)
../coq/check.sh theories/FieldTheory.v     # path relative to coq/, or absolute
```

`check.sh` loads the bundled `coq-base`/`coq-arith`/`coq-reals`/
`coq-collections` packages and runs the file through jsCoq's real Coq
kernel — genuine type-checking, not a syntax linter. Every file listed
above as "proved" was verified this way, standalone, with exit code 0.

### Cross-file `Require Import Libertad.X`

SlowRuleGameLQ.v and LinearAttention.v share a ~200-line preamble (Routh-Hurwitz
2×2 criterion) via `Require Import Libertad.RouthHurwitzLQ`.  jsCoq's CLI
cannot resolve logical-path imports without a compiled `.coq-pkg` bundle.

To build the package (needs native `coqc` matching Coq 8.17 — the same
version jsCoq uses):

```bash
python analysis/build_coq_pkg.py
```

This compiles `.v` → `.vo` with `coqc -Q theories Libertad`, zips them
into `libertad.coq-pkg`, and copies it to `wasm/` (for `check.sh`) and
`artifacts/web/coq/` (for the browser).  Once the package exists,
`check.sh` auto-detects and loads it with `--load`:

```bash
# self-contained file — works either way
../coq/check.sh theories/FieldTheory.v

# file with Require Import — needs the package built first
../coq/check.sh theories/SlowRuleGameLQ.v
```

Without `coqc`, `analysis/build_coq_web.py` falls back to embedding the
dependency source inline when generating the browser pages — so the web
version works regardless of build status.

If a real Coq toolchain becomes available (`apt-get install coq` + sudo,
or `opam`), the standard route also works:
```bash
coq_makefile -f _CoqProject -o Makefile && make
```

## Why no MathComp/Coquelicot

An earlier version of this formalization declared a dependency on
`coq-mathcomp-algebra`, `coq-mathcomp-field`, and `coq-coquelicot`, and
imported nonexistent modules (`Matrix`, `Coq.Matrix.MatrixNotations`, a
mix of Lean 4 tactic syntax inside `.v` files: `have`, `obtain ⟨...⟩`,
`<;>`) that do not compile under any Coq toolchain, this one or a real
`coqc`. Rather than chase a library this environment cannot install,
every proof above was rebuilt using only `Coq.Reals`, scoped to what that
actually supports (2×2 linear algebra done by hand, no general matrix
library; a from-scratch pigeonhole instead of a `Finite` typeclass). The
`dune`/`_CoqProject` files no longer declare the unused MathComp/
Coquelicot dependency.

See `TEST_SUMMARY.md` for the file-by-file proof status table.
