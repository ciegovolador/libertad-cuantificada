# Coq Formalization: *La libertad como acoplamiento*

This directory contains the Coq formalization of the mathematical framework from the paper "La libertad como acoplamiento: definiciones operativas, resultados elementales y una clasificación teoría-independiente" (commit 4d4b4d9).

## Structure

```
coq/
├── _CoqProject          # Coq project configuration (10 files)
├── dune                 # Dune build configuration  
├── theories/            # Main formalization (10 files, 1365 lines)
│   ├── FieldTheory.v    # Lewin field → Attention identity (Obs 1)
│   ├── Pursuit.v        # Pursuit, coupling, trichotomy (Obs 2, Prop 2)
│   ├── Continuation.v   # Linear theory, Props 3,4, Cor 1
│   ├── Stage4.v         # Slow game, Props 6-8, Thm 1
│   ├── Classification.v # Periodic table taxonomy (F1-F8 × 6 destinies)
│   ├── PeriodicTable.v  # Full block A/B tables with epistemic marks
│   ├── Bisimulation.v   # T=0 semi-conjugation, T>0 bisimulation metric
│   ├── SVDJacobianLyapunov.v # Three-scale ladder: γ=1 → |λ|=1 → Λ=0
│   ├── ThreeReadingTable.v  # Four-reading exact correspondence
│   └── Libertad.v       # Main entry point
├── lib/                 # Custom tactics and utilities (empty)
└── tests/               # Test cases (to be added)
```

## Dependencies

- Coq ≥ 8.16
- MathComp (algebra, field) - for matrices, linear algebra
- Coquelicot (real analysis, ODEs) - for Lyapunov, dynamical systems

Install via opam:
```bash
opam install coq-mathcomp-algebra coq-mathcomp-field coq-coquelicot
```

## Building

```bash
cd coq
dune build
```

Or with traditional Makefile:
```bash
coq_makefile -f _CoqProject -o Makefile
make
```

## Contents by File

### `FieldTheory.v` (69 lines)
- `Field` record: person, environment, projections, temperature
- `need`, `conditions`, `values`, `valence`, `weights`, `behavior`, `locomotion`
- **`slogan_identity`**: `(V·N)/C = behavior` (Observation 1) ✅ **Proven**

### `Pursuit.v` (146 lines)
- `PursuitState`, `gap_dynamics`
- `ReactionCurve` class with `u`, `u_deriv`
- `closure_rate`, `coupling`, `margin`, `freedom_goal`
- `Regime`: Zeno | Treadmill | RedQueen
- `classify_regime`
- **`non_identifiability_const_v`** (Observation 2) ✅ **Proven**
- **`two_level_estimator`** (Proposition 2, MVT) ✅ **Proven**

### `Continuation.v` (171 lines)
- Ideal limit `E p = λ p` (Definition 5)
- Bilateral affine game (Proposition 3)
- **`ba_stability`** ✅ **Proven**
- **`corollary1_gamma_axis`** (Corollary 1) ✅ **Proven**
- Linearized continuation (Proposition 4)
- **`prop4_continuation`** ✅ **Proven**

### `Stage4.v` (254 lines)
- Two-time-scale system (Definition 7)
- Fact 5 (Borkar) as Axiom
- Theorem 1 (local stability) as Axiom
- **`bendixson_bounds`** (Proposition 7) ✅ **Proven**
- **`pos_sym_implies_stable`** ✅ **Proven**
- **`antisym_zero_iff_real_spec`** ✅ **Proven**
- **`trace_neg_implies_unstable`** ✅ **Proven**
- LQ Jacobian (Proposition 8)
- **`LQ_regimes`** (three regimes) ✅ **Proven**
- **`LQ_reduced_nash`** (Prop 8(vi), reduced Nash) ✅ **Proven**

### `Classification.v` (145 lines)
- `Destiny` (6 fates), `RuleType` (8 rows), `EpistemicStatus` (5 marks)
- Classification cell record

### `PeriodicTable.v` (144 lines)
- Block A: 6×4 = 24 cells (discrete CA)
- Block B: 6×4 = 24 cells (continuous maps)
- Full tables with epistemic marks (⊢, ~, ≈, ∅, —)
- **`blockA_no_escape`** theorem ✅ **Proven**

### `Bisimulation.v` (117 lines)
- Probabilistic transition systems
- Bisimulation (Park 1981, Milner 1989)
- Probabilistic bisimulation (Larsen-Skou 1991)
- Bisimulation metric (Ferns-Panangaden-Precup 2004)
- Kantorovich lifting
- Semi-conjugation at T→0 (Prop 5) as Axiom

### `SVDJacobianLyapunov.v` (151 lines)
- SVD, Jacobian, Lyapunov records
- Three-scale ladder: γ=1 → |λ|=1 → Λ=0
- Non-normality & transient growth
- Wolfram class alignment (heuristic)

### `ThreeReadingTable.v` (151 lines)
- Four-reading exact correspondence (field/attention/predictive/statphys)
- Term-by-term table structure
- Free energy / fuel / potential energy distinctions
- Two routes of active inference = two freedoms

### `Libertad.v` (17 lines)
- Main entry point, imports all modules

## Proof Status

| Result | Status | File |
|--------|--------|------|
| Observation 1 (slogan identity) | ✅ **Proven** | FieldTheory.v |
| Observation 2 (non-identifiability) | ✅ **Proven** | Pursuit.v |
| Proposition 2 (two-level estimator) | ✅ **Proven** | Pursuit.v |
| Proposition 3 (bilateral affine) | ✅ **Proven** | Continuation.v |
| Corollary 1 (γ-axis with sign) | ✅ **Proven** | Continuation.v |
| Proposition 4 (linearized continuation) | ✅ **Proven** | Continuation.v |
| Proposition 7 (Bendixson bounds) | ✅ **Proven** | Stage4.v |
| Proposition 8 (LQ regimes) | ✅ **Proven** | Stage4.v |
| Proposition 8(vi) (reduced Nash) | ✅ **Proven** | Stage4.v |
| Lemma 1 (finite → periodic) | ✅ **Proven** | PeriodicTable.v |
| Proposition 5 (CA semi-conjugation) | Axiom | Bisimulation.v |
| Fact 5 (Borkar two-time-scale) | Axiom | Stage4.v |
| Theorem 1 (Lyapunov stability) | Axiom | Stage4.v |

**Total: 11 elementary results fully proven, 3 imported as Axioms**

## Next Steps

1. **Tests**: Add `tests/` with concrete examples (e.g., specific LQ parameters, CA rules)
2. **MathComp integration**: Replace placeholder matrix ops with MathComp for spectral theory
3. **Coquelicot integration**: Formalize Lyapunov proof for Theorem 1
4. **Bisimulation metric**: Complete the Kantorovich fixed-point equation

## Running Tests

Once tests are added:
```bash
cd coq
dune runtest
```

Or with Makefile:
```bash
make test
```