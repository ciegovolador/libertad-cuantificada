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
│   ├── Stage4.v           # Proposicion 7 (2x2 Routh-Hurwitz, from scratch),
│   │                      # Proposicion 8 (LQ case, closed form), real proofs;
│   │                      # Lema 2 / Teorema 1 (general n) / Hecho 5 (Borkar)
│   │                      # explicitly out of scope
│   ├── Bisimulation.v     # Lema 1, a real from-scratch pigeonhole proof
│   ├── Classification.v   # Taxonomy types (Destiny, EpistemicStatus, F1-F8):
│   ├── PeriodicTable.v    # data, not theorems (reuses Classification's types)
│   ├── ThreeReadingTable.v   # vocabulary correspondence table: data
│   ├── SVDJacobianLyapunov.v # three-scale-ladder vocabulary: data
│   └── Libertad.v         # imports everything
└── tests/                 # smoke-test files per theory
```

## What is proved, and what isn't

**Proved, zero admits, verified by an actual proof checker (see below):**
Observacion 1, Observacion 2, Proposicion 2, Proposicion 3(i,iii,iv),
Corolario 1 (full sign table), Proposicion 7 (2x2 Routh-Hurwitz, built from
scratch: a minimal `Cplx := R*R` pair type, no external complex-number
library), Proposicion 8 (the LQ closed form in full: J, trace, det, all
three regimes, the exact cycle frequency, the S+A decomposition), Lema 1
(finite + deterministic ⇒ eventually periodic, via a real pigeonhole
argument with no admitted lemmas).

**Explicitly out of scope, and why:** Proposicion 4 in general dimension n
(needs operator norms / Gelfand's formula), Lema 2 (needs the implicit
function theorem for several variables), Teorema 1 in general dimension
(needs Lyapunov-equation existence for general n), Hecho 5 / Borkar's
two-time-scale theorem (a stochastic-approximation convergence theorem —
the paper itself imports this without proving it; so does this
formalization), Proposicion 5's exact T→0 limit and the T>0 bisimulation
metric (need real-analysis limit machinery and a probabilistic
transition-system library). All of these need a linear-algebra and/or
real-analysis library well beyond `Coq.Reals` — MathComp/Coquelicot would
supply it, but are not available in the checking toolchain below (see
"Why no MathComp/Coquelicot"). Each file states its own scope explicitly
in a header comment; nothing is stubbed with a vacuous `Axiom foo : True`
standing in for unproved content — where something isn't proved, the file
says so in prose and stops.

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

**Known limitation of this method:** jsCoq's CLI here checks one file at a
time and doesn't have the project's `-Q theories Libertad` logical root
configured, so `Require Import Libertad.X` (used for the one real
cross-file dependency, `PeriodicTable.v` → `Classification.v`) can't be
checked file-by-file through `check.sh` directly. That specific pair was
verified by concatenating the two files' content (Requires stripped) and
checking the result as one unit — a faithful test of whether the
definitions are mutually consistent, just not of the exact `Require`
mechanism. A full 9-file concatenation was also tried, but produces a
false-positive scope error (each file opens `R_scope`/`string_scope`
locally, and concatenation lets that bleed across files in a way that
cannot happen across separately-compiled `.v` files) — that failure is a
test-harness artifact, not evidence against the individually-verified
files.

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
