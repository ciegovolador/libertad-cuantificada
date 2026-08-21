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
│   ├── BivectorLagrange.v # Proposicion 18, Proposicion 19 (general d;
│   │                      # corrected 2026-08-20, said "10, 11" -- stale
│   │                      # pre-2026-08-07-renumbering labels, collided
│   │                      # with the CURRENT Proposicion 10/11, which is
│   │                      # different content -- see BendixsonGeneralDim.v),
│   │                      # Lema 3 coefficient side, GENERAL dimension m
│   │                      # (Parte 2.5: lift/lift_restore/lift_restrict,
│   │                      # wcoef_*), Corolario 2 (LQ case) + action m=2
│   │                      # (iota_*), real proofs, 0 admits; action side
│   │                      # of Lema 3 at general m (Cl(m,0)) out of scope
│   ├── RedQueenIndependence.v    # Two Red Queens independence (RR1 ∧ ¬RR2
│   │                            # and RR2 ∧ ¬RR1 in LQ model, verified
│   │                            # with explicit witnesses)
│   ├── AntisymmetricFD_Bivector.v # Observacion 6: antisymmetric part of
│   │                              # the fluctuation-dissipation Jacobian
│   │                              # is nonzero in the free field (added
│   │                              # to _CoqProject 2026-08-20, missing
│   │                              # since its original commit 60b23ed)
│   ├── BendixsonGeneralDim.v # Proposicion 5 (Bendixson, general dim,
│   │                         # was 2x2-only) + Proposicion 10 complete
│   │                         # (i)/(ii)/(iii), was EMPTY -- no mathcomp,
│   │                         # sqrt-free throughout
│   ├── CliffordActionGeneralM.v # Lema 3 action side, general dimension m
│   │                             # -- CLOSED (2026-08-20): Cl(m,0)
│   │                             # axiomatized via its defining relations
│   │                             # (existence as hypothesis), full 3-case
│   │                             # commutator computation, extended by
│   │                             # induction on an explicit bound to a
│   │                             # GENERAL multi-coefficient bivector
│   │                             # against a general vector, any m
│   │                             # (lema3_action_general)
│   ├── Proposicion13BivectorGeneralDim.v # Proposicion 13(i) general m
│   │        # (e2(J)=e2(S_J)+||B_A||^2, pure trace algebra, no
│   │        # eigenvalues needed), 13(ii) m=3 concrete cross-product
│   │        # identity, 13(iii) m=3 cubic Routh-Hurwitz criterion --
│   │        # closed by degree reduction (hypothesize one real root,
│   │        # factor via a pure polynomial identity, reduce the
│   │        # quadratic factor to RouthHurwitzLQ.v's already-general
│   │        # 2x2 engine -- no new root machinery), 13(v) m=3 numeric
│   │        # refutation of Proposicion 11(a)'s slogan (added
│   │        # 2026-08-20); 13(iv) (eigenvalues of an antisymmetric
│   │        # matrix in S_J's metric) not attempted
│   ├── Corolario4TreeM2.v # Corolario 4 (arbol de decision, m=2), added
│   │        # 2026-08-20: exhaustive/exclusive 5-way split on
│   │        # (trSJ,detSJ,omega) + each branch's spectral content
│   │        # (real/complex eigenvalues, sign of real part), reusing
│   │        # Proposicion 11's det/trace split and RouthHurwitzLQ.v's
│   │        # already-general 2x2 quadratic root engine -- no new
│   │        # eigenvalue machinery built; the ODE phase-portrait names
│   │        # (nodo/espiral/etc. as literal orbit shapes) are Teorema
│   │        # 1's own vocabulary, not re-derived here
│   ├── GronwallExponentialDecay.v # Teorema 1(i), general n, item (c) of
│   │        # theories_native/SlowGameStability.v's own scope note
│   │        # (added 2026-08-20): the Gronwall step, V'(t)<=-kappa*V(t)
│   │        # => V(t)<=V(0)*exp(-kappa*t), general/standalone, WASM-
│   │        # compatible (Coq.Reals only). See LyapunovQuadraticDerivative.v
│   │        # below for item (b), also closed the same day
│   ├── LyapunovQuadraticDerivative.v # Teorema 1(i), general n, item (b)
│   │        # -- CLOSED (2026-08-20), and it turns out mathcomp-analysis
│   │        # was never needed: a curve into R^{n+1} is just n+1 ordinary
│   │        # real coordinate functions, so d/dt[theta(t)^T P theta(t)]
│   │        # along the linearized ODE delta-theta'=-J delta-theta
│   │        # reduces to finite-sum product/sum rules in plain Coq.Reals
│   │        # (V_deriv: the derivative equals -theta(t)^T Q theta(t),
│   │        # given the Lyapunov equation J^T P + P J = Q)
│   ├── LyapunovRayleighSandwich.v # the Rayleigh-sandwich rate certificate
│   │        # -- ported to WASM-compatible Coq.Reals (added 2026-08-20).
│   │        # theories_native/SlowGameStability.v has this same fact
│   │        # (pure algebra, no eigenvalues) but in native mathcomp,
│   │        # incompatible with the WASM track; without this port,
│   │        # GronwallExponentialDecay.v and LyapunovQuadraticDerivative.v
│   │        # sat in a different framework from the Rayleigh sandwich and
│   │        # could not actually be composed into one Coq proof
│   ├── Teorema1LocalStabilityAssembled.v # the full assembly (added
│   │        # 2026-08-20): given a Lyapunov certificate and a curve
│   │        # solving the linearized slow-game ODE, the curve's
│   │        # P-quadratic-form size decays exponentially -- chaining
│   │        # LyapunovRayleighSandwich.v + LyapunovQuadraticDerivative.v +
│   │        # GronwallExponentialDecay.v into one theorem. This IS
│   │        # Teorema 1(i) in general dimension, modulo (a) existence of
│   │        # P and (d) the Lyapunov linearization reduction, both still
│   │        # open (imported / classical, not narrowed by this file)
│   ├── Proposicion20VectorGamma.v # Proposicion 20 / the general "Principio
│   │        # (medicion por perturbacion)", part (d) only (added
│   │        # 2026-08-20): Gamma:=Du(v) (vectorized libertad-de-meta,
│   │        # Definicion 4 generalized) split as S+A -- margin identity
│   │        # w^T(I-Gamma)w=1-w^T S w (qform_antisym_zero, cited), the
│   │        # 3-regime classification via Rayleigh bounds on S (quad_ub/
│   │        # quad_lb, matching LyapunovRayleighSandwich.v's convention),
│   │        # and the eigenvalue real/imaginary-part bounds themselves --
│   │        # a direct instantiation of BendixsonGeneralDim.v's
│   │        # bendixson_real_part/bendixson_imag_part with Gamma's own
│   │        # S, A, not re-proved. Parts (a)/(b)/(c) of the Principio --
│   │        # including Proposicion 20's own headline vector-TFC identity
│   │        # -- are NOT covered: (b)/(c) need multivariate Frechet
│   │        # differentiability and a matrix-path Riemann integral, both
│   │        # unbuilt in this project; (a) is a one-line remark not worth
│   │        # a formal theorem on its own. Paper's own text still reads
│   │        # "No formalizado en Coq en este pase" for the parts not here
│   ├── Teorema1NonlinearPerturbation.v # Teorema 1(i), item (d) -- CLOSED
│   │        # (added 2026-08-21): the last honest gap flagged across
│   │        # GronwallExponentialDecay.v, LyapunovQuadraticDerivative.v,
│   │        # LyapunovRayleighSandwich.v, Teorema1LocalStabilityAssembled.v
│   │        # -- the Lyapunov linearization reduction, "a separate,
│   │        # classical, unmechanized step". Proved via the standard
│   │        # Lyapunov-indirect-method route: for the PERTURBED ODE
│   │        # theta'=-J theta+R(theta), if R's contribution to V' is a
│   │        # bounded fraction mu<1 of the dissipation (Hcross, the usual
│   │        # way to state "R is a small enough nonlinear remainder"
│   │        # without constructing Frechet differentiability from
│   │        # scratch), V still decays exponentially, at rate
│   │        # (1-mu)*lyap_rate (`theorema1d_nonlinear_decay`). Key reuse:
│   │        # LyapunovQuadraticDerivative.v's BigA/BigB/BigA_eq_BigB/
│   │        # inner_deriv turn out to be ODE-INDEPENDENT (only need P
│   │        # symmetric + theta differentiable); splitting
│   │        # thetaprime=thetaprime_lin+R(theta) lets BigA_after_ODE
│   │        # apply to thetaprime_lin VERBATIM, imported not re-derived.
│   ├── Teorema1InstabilityGrowth.v # Teorema 1(ii) -- CLOSED (added
│   │        # 2026-08-21): coq-verification-table.md had flagged this as
│   │        # "no intentado -- necesitaria un argumento de subespacio
│   │        # expansivo". Turns out not needed: V_deriv
│   │        # (LyapunovQuadraticDerivative.v) never assumed P positive
│   │        # definite -- only symmetry (HPsym) and the algebraic
│   │        # Lyapunov relation (HLyap). Specializing instead to P
│   │        # upper-Rayleigh-bounded and Q bounded ABOVE by a NEGATIVE
│   │        # multiple of the identity (`quad_ub n Q (-c)`, the exact
│   │        # same predicate from LyapunovRayleighSandwich.v, just a
│   │        # negative value -- no new definition) makes V grow at least
│   │        # exponentially whenever V(0)>0: an unbounded trajectory,
│   │        # i.e. instability, via an INDEFINITE quadratic Lyapunov
│   │        # function -- the standard Chetaev-style route to the
│   │        # linearization instability theorem (Khalil 2002 ch. 4, the
│   │        # same text paper.md already cites for Teorema 1(ii)), not
│   │        # an invariant-subspace construction. `gronwall_exp_growth`
│   │        # and `lyap_rayleigh_sandwich_growth` are literal sign-mirrors
│   │        # of GronwallExponentialDecay.v/LyapunovRayleighSandwich.v's
│   │        # own theorems (same MVT_cor3/Rayleigh-cross-bound technique);
│   │        # `exp_kt_deriv` is imported and reused verbatim -- it never
│   │        # depended on kappa's sign. Compiled clean first attempt.
│   ├── Proposicion20PrincipioB.v # Principio part (b), "sondeo eje por
│   │        # eje" (added 2026-08-21): Gamma's entries defined as
│   │        # per-axis derivable_pt_lim limits (`along`, direct reuse of
│   │        # Ranalysis1/Pursuit.v's own scalar machinery, one axis at a
│   │        # time -- no new differentiability primitive). Content is
│   │        # intentionally thin (close to definitional once Gamma is
│   │        # defined this way) but sets up exactly the representation
│   │        # PrincipioC.v needs for the segment restriction.
│   ├── Proposicion20PrincipioC.v # Principio part (c), the vector TFC --
│   │        # Proposicion 20's own headline claim (added 2026-08-21):
│   │        # u(v2)-u(v1) = Gammabar(v2-v1), Gammabar := int_0^1
│   │        # Gamma(seg t) dt (`vector_TFC`). CLOSED, 0 admits -- the
│   │        # RiemannInt risk flagged in the part-(d)-only pass turned
│   │        # out not to apply: Coq.Reals.RiemannInt (RiemannInt_P20/29,
│   │        # FTC_P1, primitive, antiderivative_Ucte, RiemannInt_P10/13,
│   │        # Riemann_integrable_ext, RiemannInt_const_bound) is fully
│   │        # present in the coq-reals.coq-pkg bundle check.sh loads.
│   │        # g_k(t):=u_k(seg t) is an antiderivative of the chain-rule
│   │        # expression Dg_k (Hchain -- "u is C^1" mechanized through
│   │        # its consequence, same import-not-rederive convention as
│   │        # Pursuit.v's Hderiv); Coq's own canonical antiderivative
│   │        # (RiemannInt_P29, from continuity) differs from g_k by a
│   │        # constant that cancels at the endpoints
│   │        # (antiderivative_Ucte); RiemannInt_P20 relates that to
│   │        # RiemannInt itself; RiemannInt_P10/P13 pull the entrywise
│   │        # sum out of the integral by induction (`sum_integrable`,
│   │        # transparent Fixpoint, same technique as
│   │        # BendixsonGeneralDim.v's sum_f_R0_plus/scal). First integral
│   │        # construction anywhere in this project's Coq.
│   ├── LayerNormBound.v # two survivors of the retracted (H1)/(H2)/(H4)
│   │        # LayerNorm+spectral-norm investigation (registered here
│   │        # 2026-08-21 -- the file existed and compiled already, but
│   │        # was never added to this list or TEST_SUMMARY.md, an
│   │        # orphaned-registration gap caught by the project audit):
│   │        # `z_score_sum_sq_eq_n` (the z-score identity underlying
│   │        # "LayerNorm output has fixed norm sqrt(n)") and
│   │        # `residual_growth_bound` (self-distillation accumulation is
│   │        # linear, not exponential, in t -- confirming lambda' alone
│   │        # does NOT close (H4)). Both are exactly what the source
│   │        # file's own independent adversarial check names as
│   │        # surviving clean ("lo unico que sobrevive limpio para
│   │        # Coq"); everything else in that investigation (the Banach
│   │        # self-map argument, T-regime disjointness, Theta_0
│   │        # openness under spectral norm) has real, adversarially
│   │        # confirmed gaps and is NOT formalized here or anywhere.
│   │        # Fixed this pass (was never actually run before): a
│   │        # `Variable R : nat -> R.` shadowing bug that broke every
│   │        # later use of R as the reals type, an INR/simpl
│   │        # over-reduction, and one `nra` goal too complex for this
│   │        # jsCoq build's solver (replaced with an explicit
│   │        # Rle_0_sqr-based proof).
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
argument with no admitted lemmas), Proposicion 18 (corrected 2026-08-20,
said "Proposicion 10" -- stale pre-2026-08-07-renumbering label; all
three parts, in general dimension d: inner-product symmetry,
wedge-coefficient antisymmetry, and wedge-norm-zero ⟺ linear dependence,
both directions), Proposicion 19 (corrected 2026-08-20, said "Proposicion
11"; the Lagrange identity ⟨a,b⟩² + ‖a∧b‖² = ‖a‖²‖b‖², in
general dimension d, by induction on the dimension — vectors as `nat → R`
over `sum_f_R0` finite sums, the wedge norm via its component formula, no
Clifford structure needed), Lema 3 restricted to m=2 (the isomorphism
Λ²(ℝ²) ≅ so(2) done concretely with a 4-field matrix record: injective,
surjective onto antisymmetric matrices, linear, zero-preserving, plus the
m=2 matrix-action formula), **Lema 3's coefficient side in general
dimension m** (Parte 2.5: the bijection Λ²(ℝᵐ) ≅ 𝔰𝔬(m) — strict-pair
coefficient functions B_ij (i<j, m(m−1)/2 free) ↔ antisymmetric matrices
on indices 0..m — mechanized via `lift`/`lift_restore`/`lift_restrict`
plus the pure-wedge instance `wcoef_*`), **Lema 3's action side, general
dimension m, general bivector** (`CliffordActionGeneralM.v`: Cl(m,0)
axiomatized by its defining relations, existence as hypothesis; the
commutator identity ι(B)v=(Bv−vB)/2 for a GENERAL multi-coefficient
bivector B against a general vector v, `lema3_action_general`),
and Corolario 2 in the LQ case (the
antisymmetric part of SlowRuleGameLQ.v's Jacobian is `iota` of the single bivector
coefficient B_A = −(2+c0−a0)/(2D); B_A = 0 ⟺ c0−a0 = −2 under |a0·c0|<1)
— all in `BivectorLagrange.v`. **Lema 3's action side, general dimension m**
(closed 2026-08-20 -- previously ∅, see below): `CliffordActionGeneralM.v`
axiomatizes Cl(m,0) via its defining relations (existence as hypothesis, in the
same spirit as Hecho 5/Borkar) and mechanizes the full 3-case commutator
computation ι(e_i∧e_j)·e_k against every basis vector, extends it to a
general vector v (`comm_basis_vec`) — the direct generalization of
`BivectorLagrange.v`'s m=2-only `iota_action` — and assembles this by
induction on an explicit bound into the full closed-form statement for a
GENERAL multi-coefficient bivector B against a general v, any m
(`lema3_action_general`: ι(B)v matches `mv m (lift B) v` exactly).

**Explicitly out of scope, and why:** Proposicion 4 in general dimension n
(needs operator norms / Gelfand's formula), Lema 2 (needs the implicit
function theorem for several variables), Teorema 1 in general dimension
(needs Lyapunov-equation existence for general n), Hecho 5 / Borkar's
two-time-scale theorem (a stochastic-approximation convergence theorem —
the paper itself imports this without proving it; so does this
formalization), Proposicion 5's exact T→0 limit and the T>0 bisimulation
metric (need real-analysis limit machinery and a probabilistic
transition-system library). Lema 3 in general dimension m is no longer on
this list (closed 2026-08-20, see `CliffordActionGeneralM.v` above). All of
these still on the list need a linear-algebra and/or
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
